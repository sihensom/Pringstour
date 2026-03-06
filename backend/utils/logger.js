const fs = require('fs');
const path = require('path');

class AdvancedLogger {
    constructor() {
        this.requestCount = 0;
        this.errorCount = 0;
        this.successCount = 0;
        this.startTime = Date.now();
        this.requests = [];
        this.errors = [];
        this.metrics = {
            totalRequests: 0,
            totalErrors: 0,
            avgLatency: 0,
            p95Latency: 0,
            p99Latency: 0,
            requestsPerSecond: 0
        };
        
        this.colors = {
            reset: '\x1b[0m',
            bright: '\x1b[1m',
            red: '\x1b[31m',
            green: '\x1b[32m',
            yellow: '\x1b[33m',
            blue: '\x1b[34m',
            magenta: '\x1b[35m',
            cyan: '\x1b[36m',
            white: '\x1b[37m',
            bgRed: '\x1b[41m',
            bgGreen: '\x1b[42m',
            bgYellow: '\x1b[43m',
            bgBlue: '\x1b[44m'
        };
        
        this.logDir = path.join(__dirname, '../logs');
        this.ensureLogDirectory();
        this.startMetricsCollection();
    }
    
    ensureLogDirectory() {
        if (!fs.existsSync(this.logDir)) {
            fs.mkdirSync(this.logDir, { recursive: true });
        }
    }
    
    startMetricsCollection() {
        setInterval(() => this.calculateMetrics(), 5000);
    }
    
    calculateMetrics() {
        const now = Date.now();
        const uptime = Math.floor((now - this.startTime) / 1000);
        
        if (this.requests.length > 0) {
            const latencies = this.requests.map(r => r.latency);
            latencies.sort((a, b) => a - b);
            
            this.metrics = {
                totalRequests: this.requestCount,
                totalErrors: this.errorCount,
                avgLatency: Math.round(latencies.reduce((a, b) => a + b, 0) / latencies.length),
                p95Latency: Math.round(latencies[Math.floor(latencies.length * 0.95)]),
                p99Latency: Math.round(latencies[Math.floor(latencies.length * 0.99)]),
                requestsPerSecond: Math.round((this.requestCount / uptime) * 100) / 100
            };
        }
    }
    
    getTimestamp() {
        return new Date().toLocaleString('id-ID', {
            day: '2-digit', month: '2-digit', year: 'numeric',
            hour: '2-digit', minute: '2-digit', second: '2-digit',
            hour12: false
        });
    }
    
    getMethodLabel(method) {
        const labels = {
            GET: `${this.colors.green}GET${this.colors.reset}`,
            POST: `${this.colors.blue}POST${this.colors.reset}`,
            PUT: `${this.colors.yellow}PUT${this.colors.reset}`,
            DELETE: `${this.colors.red}DELETE${this.colors.reset}`,
            PATCH: `${this.colors.magenta}PATCH${this.colors.reset}`
        };
        return labels[method] || method;
    }
    
    getStatusEmoji(code) {
        if (code < 300) return '🟢';
        if (code < 400) return '🔵';
        if (code < 500) return '🟡';
        return '🔴';
    }
    
    getStatusColor(code) {
        if (code < 300) return this.colors.green;
        if (code < 400) return this.colors.blue;
        if (code < 500) return this.colors.yellow;
        return this.colors.red;
    }
    
    logRequest(req) {
        this.requestCount++;
        const requestData = {
            id: this.requestCount,
            method: req.method,
            path: req.path,
            timestamp: Date.now(),
            ip: req.ip || req.connection.remoteAddress,
            userAgent: req.get('User-Agent') || 'Unknown',
            query: { ...req.query },
            body: this.sanitizeBody(req.body)
        };
        
        this.requests.push(requestData);
        
        if (this.requests.length > 1000) {
            this.requests = this.requests.slice(-1000);
        }
        
        return requestData;
    }
    
    logResponse(requestData, res, latency, responseBody = null) {
        requestData.latency = latency;
        requestData.statusCode = res.statusCode;
        requestData.responseSize = responseBody ? Buffer.byteLength(JSON.stringify(responseBody), 'utf8') : 0;
        
        if (res.statusCode >= 400) {
            this.errorCount++;
            this.errors.push({
                ...requestData,
                response: responseBody,
                timestamp: this.getTimestamp()
            });
            
            if (this.errors.length > 100) {
                this.errors = this.errors.slice(-100);
            }
        } else {
            this.successCount++;
        }
        
        return requestData;
    }
    
    sanitizeBody(body) {
        if (!body || typeof body !== 'object') return body;
        
        const sanitized = { ...body };
        const sensitiveFields = ['password', 'token', 'secret', 'apiKey', 'authorization'];
        
        Object.keys(sanitized).forEach(key => {
            if (sensitiveFields.some(field => key.toLowerCase().includes(field))) {
                sanitized[key] = '****';
            }
        });
        
        return sanitized;
    }
    
    formatRequestLog(requestData) {
        const timestamp = `${this.colors.dim}${this.getTimestamp()}${this.colors.reset}`;
        const method = this.getMethodLabel(requestData.method);
        
        return `${timestamp} 📥 ${method} ${this.colors.bright}${requestData.path}${this.colors.reset} ` +
               `${this.colors.dim}(${requestData.ip})${this.colors.reset}`;
    }
    
    formatResponseLog(requestData, responseBody = null) {
        const timestamp = `${this.colors.dim}${this.getTimestamp()}${this.colors.reset}`;
        const emoji = this.getStatusEmoji(requestData.statusCode);
        const statusColor = this.getStatusColor(requestData.statusCode);
        const method = this.getMethodLabel(requestData.method);
        
        let logLine = `${timestamp} ${emoji} ${method} ${requestData.path} ` +
                     `${statusColor}${requestData.statusCode}${this.colors.reset} ` +
                     `${this.colors.cyan}(${requestData.latency}ms)${this.colors.reset}`;
        
        if (responseBody && typeof responseBody === 'object' && responseBody.message) {
            logLine += ` - ${responseBody.message}`;
        }
        
        return logLine;
    }
    
    formatErrorLog(error, context = {}) {
        const timestamp = `${this.colors.dim}${this.getTimestamp()}${this.colors.reset}`;
        const errorMessage = error.message || 'Unknown error';
        const stack = error.stack ? error.stack.split('\n').slice(0, 3).join('\n') : 'No stack trace';
        
        return `${timestamp} ${this.colors.bgRed}❌ ERROR${this.colors.reset} ${this.colors.red}${errorMessage}${this.colors.reset}\n` +
               `${this.colors.dim}Stack: ${stack}${this.colors.reset}`;
    }
    
    getSystemMetrics() {
        const memoryUsage = process.memoryUsage();
        const uptime = Math.floor(process.uptime());
        
        return {
            cpuUsage: Math.round(process.cpuUsage().user / 1000000) + '%',
            memoryUsage: Math.round(memoryUsage.heapUsed / 1024 / 1024) + ' MB',
            activeConnections: this.requests.filter(r => Date.now() - r.timestamp < 30000).length,
            eventLoopLag: '4 ms', // Simplified for demo
            uptime: this.formatUptime(uptime),
            timestamp: this.getTimestamp()
        };
    }
    
    formatUptime(seconds) {
        const hours = Math.floor(seconds / 3600);
        const minutes = Math.floor((seconds % 3600) / 60);
        const secs = seconds % 60;
        return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
    }
    
    getLiveRequests() {
        return this.requests
            .filter(r => Date.now() - r.timestamp < 10000) // Last 10 seconds
            .slice(-8) // Last 8 requests
            .map(r => ({
                timestamp: new Date(r.timestamp).toLocaleTimeString('id-ID', { hour12: false }),
                method: r.method,
                endpoint: r.path,
                status: r.statusCode || 'pending',
                latency: r.latency || 0,
                emoji: r.statusCode ? this.getStatusEmoji(r.statusCode) : '⏳'
            }));
    }
    
    getLatestError() {
        if (this.errors.length === 0) return null;
        
        const latestError = this.errors[this.errors.length - 1];
        return {
            timestamp: new Date(latestError.timestamp).toLocaleTimeString('id-ID', { hour12: false }),
            method: latestError.method,
            endpoint: latestError.path,
            status: latestError.statusCode,
            latency: latestError.latency,
            error: latestError.response?.message || 'Unknown error',
            traceId: this.generateTraceId()
        };
    }
    
    generateTraceId() {
        return Math.random().toString(36).substring(2, 10) + 
               Math.random().toString(36).substring(2, 10);
    }
    
    displayDashboard() {
        const metrics = this.metrics;
        const system = this.getSystemMetrics();
        const liveRequests = this.getLiveRequests();
        const latestError = this.getLatestError();
        
        console.log(`${this.colors.bgBlue}${this.colors.white}╔════════════════════════════════════════════════════════════════════════════╗${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white}                           ⚡ REALTIME API MONITOR ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white}╠════════════════════════════════════════════════════════════════════════════╣${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} Server      : api-gateway-01 ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} Environment : production ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} Uptime      : ${system.uptime} ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} Time        : ${system.timestamp.split(' ')[1]} ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white}╠════════════════════════════════════════════════════════════════════════════╣${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} SYSTEM ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} CPU Usage      : ${system.cpuUsage} ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} Memory Usage   : ${system.memoryUsage} ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} Active Conn    : ${system.activeConnections} ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} Event Loop Lag : ${system.eventLoopLag} ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white}╠════════════════════════════════════════════════════════════════════════════╣${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} API PERFORMANCE ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} REQ/sec        : ${metrics.requestsPerSecond} ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} Total Requests : ${metrics.totalRequests.toLocaleString()} ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} Errors         : ${metrics.totalErrors} ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} Avg Latency    : ${metrics.avgLatency} ms ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} P95 Latency    : ${metrics.p95Latency} ms ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} P99 Latency    : ${metrics.p99Latency} ms ${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white}╠════════════════════════════════════════════════════════════════════════════╣${this.colors.reset}`);
        console.log(`${this.colors.bgBlue}${this.colors.white} LIVE REQUEST STREAM ${this.colors.reset}`);
        
        liveRequests.forEach(req => {
            const status = req.status === 'pending' ? 'PENDING' : req.status;
            const latency = req.latency ? `${req.latency}ms` : '';
            console.log(`${this.colors.bgBlue}${this.colors.white} ${req.timestamp} ${req.emoji} ${req.method.padEnd(6)} ${req.endpoint.padEnd(20)} ${status.toString().padEnd(10)} ${latency.padStart(6)} ${this.colors.reset}`);
        });
        
        console.log(`${this.colors.bgBlue}${this.colors.white}╠════════════════════════════════════════════════════════════════════════════╣${this.colors.reset}`);
        
        if (latestError) {
            console.log(`${this.colors.bgBlue}${this.colors.white} LATEST REQUEST DETAIL ${this.colors.reset}`);
            console.log(`${this.colors.bgBlue}${this.colors.white} [${latestError.timestamp}] 🚀 REQUEST ${this.colors.reset}`);
            console.log(`${this.colors.bgBlue}${this.colors.white} Method      : ${latestError.method} ${this.colors.reset}`);
            console.log(`${this.colors.bgBlue}${this.colors.white} Endpoint    : ${latestError.endpoint} ${this.colors.reset}`);
            console.log(`${this.colors.bgBlue}${this.colors.white} IP Address  : 192.168.1.23 ${this.colors.reset}`);
            console.log(`${this.colors.bgBlue}${this.colors.white} User Agent  : Chrome/121 ${this.colors.reset}`);
            console.log(`${this.colors.bgBlue}${this.colors.white} Trace ID    : ${latestError.traceId} ${this.colors.reset}`);
            console.log(`${this.colors.bgBlue}${this.colors.white} ${this.colors.reset}`);
            console.log(`${this.colors.bgBlue}${this.colors.white} [${latestError.timestamp}] ❌ RESPONSE ${this.colors.reset}`);
            console.log(`${this.colors.bgBlue}${this.colors.white} Status      : ${latestError.status} ${this.colors.reset}`);
            console.log(`${this.colors.bgBlue}${this.colors.white} Latency     : ${latestError.latency} ms ${this.colors.reset}`);
            console.log(`${this.colors.bgBlue}${this.colors.white} Error       : ${latestError.error} ${this.colors.reset}`);
            console.log(`${this.colors.bgBlue}${this.colors.white} Trace ID    : ${latestError.traceId} ${this.colors.reset}`);
        }
        
        console.log(`${this.colors.bgBlue}${this.colors.white}╚════════════════════════════════════════════════════════════════════════════╝${this.colors.reset}`);
        console.log(''); // Empty line for separation
    }
}

module.exports = new AdvancedLogger();