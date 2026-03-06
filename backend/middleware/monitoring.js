const logger = require('../utils/logger');

function monitoringMiddleware(req, res, next) {
    const startTime = Date.now();
    
    // Log incoming request
    const requestData = logger.logRequest(req);
    console.log(logger.formatRequestLog(requestData));
    
    // Log request body for non-GET requests
    if (['POST', 'PUT', 'PATCH', 'DELETE'].includes(req.method) && Object.keys(req.body).length > 0) {
        console.log(`${logger.colors.dim}              │${logger.colors.reset}  Data: ${JSON.stringify(requestData.body, null, 2).replace(/\n/g, '\n              │  ')}`);
    }
    
    // Log query parameters
    if (Object.keys(req.query).length > 0) {
        console.log(`${logger.colors.dim}              │${logger.colors.reset}  Query: ${JSON.stringify(req.query, null, 2).replace(/\n/g, '\n              │  ')}`);
    }
    
    // Capture original send method
    const originalSend = res.send;
    let responseBody = null;
    
    res.send = function(body) {
        responseBody = body;
        return originalSend.apply(this, arguments);
    };
    
    // Handle response completion
    res.on('finish', () => {
        const latency = Date.now() - startTime;
        
        try {
            const parsedBody = typeof responseBody === 'string' ? 
                JSON.parse(responseBody) : responseBody;
            
            // Log response
            const responseData = logger.logResponse(requestData, res, latency, parsedBody);
            console.log(logger.formatResponseLog(responseData, parsedBody));
            
            // Log detailed response for errors or important operations
            if (res.statusCode >= 400 || ['POST', 'PUT', 'DELETE'].includes(req.method)) {
                if (parsedBody && typeof parsedBody === 'object') {
                    console.log(`${logger.colors.dim}              │${logger.colors.reset}  Response: ${JSON.stringify(parsedBody, null, 2).replace(/\n/g, '\n              │  ')}`);
                }
            }
            
        } catch (error) {
            // If response is not JSON, log as text
            const responseData = logger.logResponse(requestData, res, latency, responseBody);
            console.log(logger.formatResponseLog(responseData));
        }
        
        console.log(`${logger.colors.dim}──────────────────────────────────────────────${logger.colors.reset}`);
    });
    
    next();
}

function errorHandlingMiddleware(error, req, res, next) {
    const errorLog = logger.formatErrorLog(error, {
        method: req.method,
        path: req.path,
        ip: req.ip || req.connection.remoteAddress
    });
    
    console.error(errorLog);
    
    // Log to error file
    const errorData = {
        timestamp: new Date().toISOString(),
        method: req.method,
        path: req.path,
        error: error.message,
        stack: error.stack,
        ip: req.ip || req.connection.remoteAddress,
        userAgent: req.get('User-Agent')
    };
    
    // You can add file logging here if needed
    
    res.status(500).json({
        success: false,
        message: 'Internal server error',
        error: process.env.NODE_ENV === 'development' ? error.message : 'Something went wrong',
        traceId: logger.generateTraceId()
    });
}

function dashboardMiddleware(req, res, next) {
    if (req.path === '/api/monitor/dashboard') {
        logger.displayDashboard();
        return res.json({
            status: 'Dashboard displayed in console',
            timestamp: new Date().toISOString()
        });
    }
    next();
}

function metricsMiddleware(req, res, next) {
    if (req.path === '/api/monitor/metrics') {
        return res.json({
            system: logger.getSystemMetrics(),
            api: logger.metrics,
            requests: {
                total: logger.requestCount,
                success: logger.successCount,
                errors: logger.errorCount,
                live: logger.getLiveRequests().length
            },
            latestError: logger.getLatestError(),
            timestamp: new Date().toISOString()
        });
    }
    next();
}

module.exports = {
    monitoringMiddleware,
    errorHandlingMiddleware,
    dashboardMiddleware,
    metricsMiddleware
};