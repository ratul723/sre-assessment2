Name: Radwanul Habib Ratul   
Email: ratul327422gmail.com   
Time taken: 8-10 hours   
Environment used (kind/minikube): Kind  
Any assumptions: They are given below
The system was originally running test code, not production-ready code.  
The Go app had major issues (memory leak, race condition, delays) that affected performance and stability.   
Dockerfile and Kubernetes configs were misconfigured, suggesting they weren’t properly tested earlier.  
Logging was minimal, making debugging difficult.   
HPA couldn’t scale correctly due to wrong metrics and missing policies.   
Most failures in logs were caused by intentional test logic accidentally left in the code.   



