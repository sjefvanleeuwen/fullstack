# GraphQL API Documentation

## Overview

The CMS API is built using **Hot Chocolate v13.9.0** with **.NET 9** and provides a comprehensive GraphQL interface for content management operations with full observability.

## 🚀 Getting Started

### Accessing the API

After running `.\start.ps1`, the GraphQL API is available at:

- **GraphQL Endpoint**: http://localhost:5000/graphql
- **GraphQL Playground**: http://localhost:5000/graphql (Interactive UI)
- **Metrics Endpoint**: http://localhost:5000/metrics (Prometheus format)
- **Health Check**: http://localhost:5000/health

### Quick Test

```powershell
# Test schema introspection
$query = @{ query = "{ __schema { types { name } } }" }
Invoke-RestMethod -Uri "http://localhost:5000/graphql" -Method Post -Body ($query | ConvertTo-Json) -ContentType "application/json"
```

## 📊 Observability Integration

Every GraphQL request is automatically:
- **Traced** in Jaeger (distributed tracing)
- **Metered** in Prometheus (request rates, durations)
- **Monitored** in Grafana (real-time dashboards)
- **Health-checked** for service reliability

## Schema Structure

### Types

#### Content
```graphql
type Content {
  id: ID!
  title: String!
  slug: String!
  body: String!
  status: ContentStatus!
  createdAt: DateTime!
  updatedAt: DateTime!
  author: User!
  tags: [Tag!]!
}
```

#### User
```graphql
type User {
  id: ID!
  username: String!
  email: String!
  role: UserRole!
  createdAt: DateTime!
}
```

#### Tag
```graphql
type Tag {
  id: ID!
  name: String!
  slug: String!
  contentCount: Int!
}
```

### Enums

#### ContentStatus
```graphql
enum ContentStatus {
  DRAFT
  PUBLISHED
  ARCHIVED
}
```

#### UserRole
```graphql
enum UserRole {
  ADMIN
  EDITOR
  AUTHOR
  VIEWER
}
```

## Queries

### Get Content
```graphql
query GetContent($id: ID!) {
  content(id: $id) {
    id
    title
    slug
    body
    status
    createdAt
    updatedAt
    author {
      username
      email
    }
    tags {
      name
      slug
    }
  }
}
```

### List Content
```graphql
query ListContent($filter: ContentFilter, $sort: ContentSort, $pagination: PaginationInput) {
  contents(filter: $filter, sort: $sort, pagination: $pagination) {
    items {
      id
      title
      slug
      status
      createdAt
      author {
        username
      }
    }
    totalCount
    pageInfo {
      hasNextPage
      hasPreviousPage
    }
  }
}
```

## Mutations

### Create Content
```graphql
mutation CreateContent($input: CreateContentInput!) {
  createContent(input: $input) {
    content {
      id
      title
      slug
      status
    }
    errors {
      message
      field
    }
  }
}
```

### Update Content
```graphql
mutation UpdateContent($id: ID!, $input: UpdateContentInput!) {
  updateContent(id: $id, input: $input) {
    content {
      id
      title
      updatedAt
    }
    errors {
      message
      field
    }
  }
}
```

## Subscriptions

### Content Updates
```graphql
subscription ContentUpdated($contentId: ID) {
  contentUpdated(contentId: $contentId) {
    id
    title
    status
    updatedAt
  }
}
```

### Real-time Notifications
```graphql
subscription NotificationReceived($userId: ID!) {
  notificationReceived(userId: $userId) {
    id
    message
    type
    createdAt
  }
}
```

## Error Handling

The API uses a standardized error format:

```graphql
type Error {
  message: String!
  field: String
  code: String
}
```

Common error codes:
- `VALIDATION_ERROR`: Input validation failed
- `NOT_FOUND`: Requested resource not found
- `UNAUTHORIZED`: Authentication required
- `FORBIDDEN`: Insufficient permissions
- `RATE_LIMIT_EXCEEDED`: Too many requests

## Authentication

All mutations and some queries require authentication via JWT tokens:

```http
Authorization: Bearer <jwt-token>
```

## Rate Limiting

API requests are limited to:
- 1000 requests per hour for authenticated users
- 100 requests per hour for unauthenticated users

## Examples

See the [Examples](./examples.md) section for complete query and mutation examples with variables.