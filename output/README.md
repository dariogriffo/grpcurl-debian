<div align="center">

# grpcurl

**Like cURL, but for gRPC.**

![GitHub Release](https://img.shields.io/github/v/release/fullstorydev/grpcurl?display_name=tag)
![GitHub License](https://img.shields.io/github/license/fullstorydev/grpcurl)

</div>

## About

grpcurl is a command-line tool for interacting with gRPC servers. Requests and
responses are written as JSON, and unary, client-streaming, server-streaming and
bidirectional-streaming methods are all supported.

It gets the service schema from the server through gRPC server reflection, or
from `.proto` sources (`-import-path`, `-proto`) or compiled protoset files
(`-protoset`). Connections use TLS by default; `-plaintext`, client certificates
(`-cert`, `-key`) and Unix sockets (`-unix`) are supported.

- `grpcurl -plaintext localhost:8080 list`
- `grpcurl -plaintext localhost:8080 describe my.package.Service`
- `grpcurl -d '{"id": 1234}' grpc.example.com:443 my.package.Service/GetThing`

**[Read the documentation](https://github.com/fullstorydev/grpcurl#readme)**
