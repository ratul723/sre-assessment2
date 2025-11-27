from flask import Flask, request
import logging
import sys
from datetime import datetime

# Configure logging to write to both stdout and file
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('/var/log/test2/sidecar.log'),
        logging.StreamHandler(sys.stdout)
    ]
)

app = Flask(__name__)

@app.route("/proxy", methods=['GET', 'POST', 'PUT', 'DELETE', 'PATCH'])
def proxy():
    """
    Proxy endpoint that forwards requests to the main application.
    Fixed: Removed random failures, timeouts, and 504 errors.
    """
    start_time = datetime.now()
    client_ip = request.remote_addr
    method = request.method
    path = request.path
    
    logging.info(f"Proxy request received: {method} {path} from {client_ip}")
    
    try:
        # Fixed: Removed random failure logic (random.random() < 0.2)
        # Fixed: Removed artificial 3-second delay (time.sleep(3))
        # Fixed: Removed 504 gateway error returns
        
        # In a real proxy, this would forward the request to the main app
        # For now, return success response with proper logging
        response_data = {
            "status": "ok",
            "message": "Request processed successfully",
            "timestamp": datetime.now().isoformat()
        }
        
        duration = (datetime.now() - start_time).total_seconds()
        logging.info(f"Proxy request completed: {method} {path} from {client_ip} - Status: 200 - Duration: {duration:.3f}s")
        
        return response_data, 200
        
    except Exception as e:
        duration = (datetime.now() - start_time).total_seconds()
        logging.error(f"Proxy request failed: {method} {path} from {client_ip} - Error: {str(e)} - Duration: {duration:.3f}s")
        return {"status": "error", "message": str(e)}, 500

@app.route("/health", methods=['GET'])
def health():
    """Health check endpoint for the proxy."""
    logging.info(f"Health check from {request.remote_addr}")
    return {"status": "healthy"}, 200

if __name__ == "__main__":
    logging.info("Starting sidecar proxy on 0.0.0.0:9000")
    app.run(host="0.0.0.0", port=9000, debug=False)

