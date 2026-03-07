const logger = require('./logger');

// Utility functions for API response standardization
class ApiHelpers {
    // Convert database snake_case to camelCase for API responses
    static snakeToCamel(obj) {
        if (!obj || typeof obj !== 'object') return obj;
        
        if (Array.isArray(obj)) {
            return obj.map(item => this.snakeToCamel(item));
        }
        
        const camelCaseObj = {};
        for (const key in obj) {
            if (obj.hasOwnProperty(key)) {
                const camelKey = key.replace(/_([a-z])/g, (_, letter) => letter.toUpperCase());
                camelCaseObj[camelKey] = this.snakeToCamel(obj[key]);
            }
        }
        return camelCaseObj;
    }

    // Convert camelCase to snake_case for database operations
    static camelToSnake(obj) {
        if (!obj || typeof obj !== 'object') return obj;
        
        if (Array.isArray(obj)) {
            return obj.map(item => this.camelToSnake(item));
        }
        
        const snakeCaseObj = {};
        for (const key in obj) {
            if (obj.hasOwnProperty(key)) {
                const snakeKey = key.replace(/[A-Z]/g, letter => `_${letter.toLowerCase()}`);
                snakeCaseObj[snakeKey] = this.camelToSnake(obj[key]);
            }
        }
        return snakeCaseObj;
    }

    // Standard success response
    static successResponse(data, message = 'Success') {
        return {
            success: true,
            message,
            data: this.snakeToCamel(data)
        };
    }

    // Standard error response
    static errorResponse(message, statusCode = 500) {
        logger.logError(message);
        return {
            success: false,
            message,
            statusCode
        };
    }

    // Validate required fields
    static validateRequiredFields(body, requiredFields) {
        const missingFields = [];
        
        for (const field of requiredFields) {
            if (body[field] === undefined || body[field] === null || body[field] === '') {
                missingFields.push(field);
            }
        }
        
        if (missingFields.length > 0) {
            return `Missing required fields: ${missingFields.join(', ')}`;
        }
        
        return null;
    }
}

module.exports = ApiHelpers;