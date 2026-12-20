// Package middleware provides HTTP middleware functions for the monster-panel web panel,
// including domain validation utilities.
package middleware

import (
	"net"
	"net/http"
	"strings"

	"github.com/gin-gonic/gin"
)

// DomainValidatorMiddleware returns a Gin middleware that validates the request domain.
// It extracts the host from the request, strips any port number, and compares it
// against the configured domain. Requests from unauthorized domains are rejected
// with HTTP 403 Forbidden status.
func DomainValidatorMiddleware(domain string) gin.HandlerFunc {
	return func(c *gin.Context) {
		// behind a managed edge the panel is reached through a proxy: the Host header can carry
		// the internal address while X-Forwarded-Host carries the public domain the client used
		host := c.Request.Host
		if colonIndex := strings.LastIndex(host, ":"); colonIndex != -1 {
			host, _, _ = net.SplitHostPort(c.Request.Host)
		}
		if fwd := c.GetHeader("X-Forwarded-Host"); fwd != "" {
			if h, _, err := net.SplitHostPort(fwd); err == nil {
				host = h
			} else {
				host = fwd
			}
		}

		if host != domain {
			c.AbortWithStatus(http.StatusForbidden)
			return
		}

		c.Next()
	}
}
