# Production Incident Report

**Incident ID:** INC-2025-11-27-001  
**Date:** November 27, 2025  
**Severity:** Critical  
**Status:** Resolved  

---

## Summary

Multiple critical bugs were discovered in the production application causing service degradation, memory leaks, and intermittent failures. The issues included intentional test code left in production, memory leaks, race conditions, artificial latency, and unreliable health checks. All issues have been identified and fixed.

---

## Impact

### User Impact
- **Availability**: 20% of requests failing through sidecar proxy
- **Performance**: All requests delayed by 2+ seconds
- **Reliability**: Intermittent failures and unpredictable behavior
- **User Experience**: Severely degraded

### System Impact
- **Memory**: Continuous growth leading to potential OOMKills
- **CPU**: Wasted resources on artificial delays
- **Stability**: Pods restarting due to health check failures
- **Observability**: No logs available for debugging

### Business Impact
- Service unavailability affecting users
- Poor performance causing user complaints
- Operational overhead for incident response

---

## Root Cause

### Primary Causes
1. **Intentional Test Code in Production**
   - Sidecar proxy: 20% random failure rate with 3-second delays
   - Health endpoint: 50% random failure rate
   - Application: 2-second artificial delay on every request

2. **Memory Leak**
   - Unbounded global slice growing indefinitely
   - No cleanup mechanism
   - Eventually causes OOMKills

3. **Race Condition**
   - Concurrent access to shared slice without proper synchronization
   - Potential data corruption and crashes

4. **Missing Observability**
   - No logging configured
   - Empty log files
   - Impossible to debug issues

5. **Configuration Issues**
   - Wrong ports, resource limits, and health probes in Kubernetes
   - Incorrect HPA metrics configuration
   - Dockerfile security and build issues

---

## Timeline

### November 27, 2025

**10:00 AM** - Application and sidecar proxy started with all bugs active

**10:05 AM** - First incident detected:
- User request delayed by 2 seconds (application)
- Sidecar proxy failed with 3-second timeout (20% failure rate triggered)

**10:12 AM** - Health check performed (50% chance of failure)

**Throughout Day** - Continuous issues:
- All requests experiencing 2-second delays
- 20% of requests failing through sidecar
- Memory gradually increasing
- Health checks failing intermittently

**Incident Response** - Issues identified through code analysis and log review

**Resolution** - All bugs fixed and deployed

---

## Fixes Applied

### Application Fixes (`app/server.go`)
- ✅ Removed memory leak (unbounded `leak` slice)
- ✅ Fixed race condition (removed unsafe concurrent access)
- ✅ Removed 2-second artificial delay
- ✅ Fixed health endpoint (always returns 200 OK)
- ✅ Added comprehensive logging

### Sidecar Proxy Fixes (`sidecar/proxy.py`)
- ✅ Removed 20% random failure logic
- ✅ Removed 3-second artificial delays
- ✅ Removed 504 gateway error returns
- ✅ Added proper logging to file and stdout

### Dockerfile Fixes
- ✅ Added CA certificates for HTTPS support
- ✅ Fixed binary copy path
- ✅ Fixed exposed port (80 → 8080)
- ✅ Added non-root user for security
- ✅ Optimized build layer structure

### Kubernetes Fixes
- ✅ Fixed port configuration (80 → 8080)
- ✅ Fixed readiness/liveness probes
- ✅ Increased resource limits (50m/50Mi → 500m/512Mi)
- ✅ Fixed image pull policy
- ✅ Removed non-existent sidecar container
- ✅ Fixed service and network policy selectors

### HPA Fixes
- ✅ Fixed metrics definition (Value → Utilization)
- ✅ Set appropriate CPU utilization target (70%)
- ✅ Added scaling behavior configuration

---

## Preventive Actions

### Code Quality
1. **Code Review Process**
   - Mandatory review for all production code
   - Checklist to identify test code and intentional bugs
   - Automated code scanning for common issues

2. **Testing Standards**
   - Separate test utilities from production code
   - Clear separation of test and production environments
   - Automated testing before deployment

3. **Code Standards**
   - No intentional failures in production code
   - All shared resources must be thread-safe
   - Bounded data structures or cleanup mechanisms required

### Deployment Process
1. **Pre-Deployment Checks**
   - Verify no test code in production builds
   - Validate resource limits and configurations
   - Check health endpoints are reliable

2. **Configuration Management**
   - Version control for all configurations
   - Automated validation of Kubernetes manifests
   - Standard templates for deployments

### Resource Management
1. **Memory Management**
   - Code review for unbounded data structures
   - Memory profiling in staging
   - Monitoring for memory leaks

2. **Performance Standards**
   - No artificial delays in production
   - Performance benchmarks and SLAs
   - Regular performance testing

---

## Monitoring or Alerting Improvements

### Metrics to Monitor
1. **Application Metrics**
   - Request latency (p50, p95, p99)
   - Request error rate
   - Memory usage trends
   - CPU utilization
   - Health check success rate

2. **Infrastructure Metrics**
   - Pod restart count
   - Resource usage (CPU, memory)
   - HPA scaling events
   - Network errors

### Alerts to Configure
1. **Critical Alerts**
   - Request error rate > 5%
   - Request latency p95 > 1 second
   - Memory usage > 80% of limit
   - Health check failure rate > 10%
   - Pod restart rate > 3 per hour

2. **Warning Alerts**
   - Request latency p95 > 500ms
   - Memory usage > 70% of limit
   - CPU usage > 80% of limit
   - HPA scaling frequently

### Logging Improvements
1. **Structured Logging**
   - Implement structured logging (JSON format)
   - Include request IDs for correlation
   - Log levels (INFO, WARN, ERROR)

2. **Log Aggregation**
   - Centralized log collection (ELK, Splunk, etc.)
   - Log retention policies
   - Searchable log interface

3. **Log Monitoring**
   - Alert on error rate spikes
   - Monitor for specific error patterns
   - Track request patterns

### Dashboards
1. **Application Dashboard**
   - Request rate and latency
   - Error rate and types
   - Resource usage
   - Health check status

2. **Infrastructure Dashboard**
   - Pod status and restarts
   - Resource utilization
   - HPA scaling history
   - Network metrics

---

## Conclusion

All critical bugs have been identified and fixed. The root causes were primarily intentional test code left in production and missing observability. With the fixes applied and preventive measures in place, the service is now stable and reliable. Continuous monitoring and alerting will help detect and prevent similar issues in the future.

**Report Prepared By:** SRE Team  
**Date:** November 27, 2025  
**Next Review:** December 27, 2025

