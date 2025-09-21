# Create HTTP metrics dashboard with correct data source UID
$grafanaUrl = "http://localhost:3000"
$auth = "Basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("admin:admin"))

Write-Host "Creating HTTP metrics dashboard..."

$dashboard = @{
    dashboard = @{
        id = $null
        title = "CMS HTTP Metrics"
        tags = @("cms", "http")
        timezone = "browser"
        refresh = "5s"
        time = @{
            from = "now-15m"
            to = "now"
        }
        panels = @(
            @{
                id = 1
                title = "Total HTTP Requests"
                type = "stat"
                gridPos = @{ h = 6; w = 8; x = 0; y = 0 }
                targets = @(
                    @{
                        expr = "http_requests_received_total"
                        refId = "A"
                        datasource = @{
                            type = "prometheus"
                            uid = "PBFA97CFB590B2093"
                        }
                    }
                )
                fieldConfig = @{
                    defaults = @{
                        color = @{ mode = "thresholds" }
                        unit = "short"
                        thresholds = @{
                            mode = "absolute"
                            steps = @(
                                @{ color = "green"; value = $null }
                                @{ color = "red"; value = 80 }
                            )
                        }
                    }
                }
            }
            @{
                id = 2
                title = "Request Rate"
                type = "stat" 
                gridPos = @{ h = 6; w = 8; x = 8; y = 0 }
                targets = @(
                    @{
                        expr = "rate(http_requests_received_total[1m])"
                        refId = "A"
                        datasource = @{
                            type = "prometheus"
                            uid = "PBFA97CFB590B2093"
                        }
                    }
                )
                fieldConfig = @{
                    defaults = @{
                        color = @{ mode = "thresholds" }
                        unit = "reqps"
                        thresholds = @{
                            mode = "absolute"
                            steps = @(
                                @{ color = "green"; value = $null }
                                @{ color = "yellow"; value = 1 }
                                @{ color = "red"; value = 5 }
                            )
                        }
                    }
                }
            }
            @{
                id = 3
                title = "Service Health"
                type = "stat"
                gridPos = @{ h = 6; w = 8; x = 16; y = 0 }
                targets = @(
                    @{
                        expr = "up{job=`"cms-gateway`"}"
                        refId = "A"
                        datasource = @{
                            type = "prometheus"
                            uid = "PBFA97CFB590B2093"
                        }
                    }
                )
                fieldConfig = @{
                    defaults = @{
                        color = @{ mode = "thresholds" }
                        unit = "short"
                        thresholds = @{
                            mode = "absolute"
                            steps = @(
                                @{ color = "red"; value = $null }
                                @{ color = "green"; value = 1 }
                            )
                        }
                        mappings = @(
                            @{
                                options = @{
                                    "0" = @{ text = "DOWN"; color = "red" }
                                    "1" = @{ text = "UP"; color = "green" }
                                }
                                type = "value"
                            }
                        )
                    }
                }
            }
            @{
                id = 4
                title = "HTTP Requests Over Time"
                type = "timeseries"
                gridPos = @{ h = 8; w = 24; x = 0; y = 6 }
                targets = @(
                    @{
                        expr = "rate(http_requests_received_total[1m])"
                        refId = "A"
                        datasource = @{
                            type = "prometheus"
                            uid = "PBFA97CFB590B2093"
                        }
                        legendFormat = "{{method}} {{endpoint}}"
                    }
                )
                fieldConfig = @{
                    defaults = @{
                        color = @{ mode = "palette-classic" }
                        unit = "reqps"
                        custom = @{
                            drawStyle = "line"
                            lineInterpolation = "linear"
                            lineWidth = 1
                            fillOpacity = 0.1
                            gradientMode = "none"
                            spanNulls = $false
                            pointSize = 5
                            stacking = @{
                                mode = "none"
                                group = "A"
                            }
                            axisPlacement = "auto"
                            axisLabel = ""
                            scaleDistribution = @{
                                type = "linear"
                            }
                            hideFrom = @{
                                legend = $false
                                tooltip = $false
                                vis = $false
                            }
                            thresholdsStyle = @{
                                mode = "off"
                            }
                        }
                    }
                }
                options = @{
                    tooltip = @{
                        mode = "single"
                        sort = "none"
                    }
                    legend = @{
                        displayMode = "list"
                        placement = "bottom"
                    }
                }
            }
        )
    }
    overwrite = $true
}

$response = Invoke-RestMethod -Uri "$grafanaUrl/api/dashboards/db" -Method POST -Body ($dashboard | ConvertTo-Json -Depth 15) -ContentType "application/json" -Headers @{"Authorization"=$auth}

Write-Host "HTTP metrics dashboard created successfully!"
Write-Host "Dashboard URL: $grafanaUrl/d/$($response.uid)/$($response.slug)"