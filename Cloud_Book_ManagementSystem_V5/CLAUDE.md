# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Cloud Book Management System V3 - A web-based library management system built with Spring MVC, MyBatis, and JSP. The system supports book borrowing/returning, user management, and statistical reporting with role-based access control (Admin vs. Regular User).

## Build and Run Commands

### Build the Project
```bash
mvn clean package
```

### Run Tests
```bash
mvn test
```

### Deploy
The project packages as a WAR file (`packaging>war</packaging>` in pom.xml). Deploy the generated WAR from `target/` directory to a servlet container (Tomcat, etc.).

### Database Setup
1. Create MySQL database named `cloud_book`
2. Execute the schema from `database_update.sql`
3. Configure database connection in `src/main/resources/jdbc.properties`:
   - Default connection: `jdbc:mysql://localhost:3306/cloud_book`
   - Update `jdbc.username` and `jdbc.password` as needed

## Architecture

### Technology Stack
- **Java 8** (compiler source/target)
- **Spring Framework 5.2.8** (Core, MVC, JDBC, Transaction)
- **MyBatis 3.5.2** with Spring integration
- **Druid** connection pool
- **PageHelper 5.2.0** for pagination
- **Jackson 2.13.0** for JSON processing
- **Commons FileUpload 1.4** for file uploads
- **JSP/JSTL** for views

### Project Structure

**Package: `fanyanzhi`**

```
src/main/java/fanyanzhi/
├── config/              # Spring & MyBatis configuration (Java-based, no XML)
│   ├── ServletContainersInitConfig.java  # Entry point, replaces web.xml
│   ├── SpringConfig.java                  # Spring container, transaction mgmt
│   ├── SpringMvcConfig.java               # MVC config, interceptors, file upload
│   ├── MyBatisConfig.java                 # MyBatis + PageHelper setup
│   ├── JdbcConfig.java                    # Druid datasource config
│   └── EncodingFilter.java                # Character encoding filter
├── controller/          # REST endpoints (JSON responses)
│   ├── BookController.java                # Book CRUD, borrow/return operations
│   ├── UserController.java                # User login, CRUD, avatar upload
│   ├── RecordController.java              # Borrowing history queries
│   ├── StatisticsController.java          # Statistics dashboards
│   └── FileController.java                # File upload handling
├── service/impl/        # Business logic implementations
├── mapper/              # MyBatis mapper interfaces
├── domain/              # Entity classes (Book, User, Record, Tag, etc.)
├── dto/                 # Data transfer objects for statistics
├── entity/              # Common entities (Result, PageResult)
├── interceptor/         # Request interceptors
│   └── ResourcesInterceptor.java          # Role-based access control
└── utils/               # Utility classes

src/main/resources/
├── fanyanzhi/mapper/    # MyBatis XML mapper files
├── jdbc.properties      # Database connection config
└── ignoreUrl.properties # URLs accessible to non-admin users

src/main/webapp/
├── admin/               # JSP views (all under /admin/ prefix)
└── css/js/img/         # Static resources
```

### Configuration Architecture

**Zero XML Web Config**: Uses `ServletContainersInitConfig extends AbstractAnnotationConfigDispatcherServletInitializer` to initialize:
- **Spring Root Container**: `SpringConfig.class` (service layer, transaction, MyBatis)
- **Spring MVC Container**: `SpringMvcConfig.class` (controllers, interceptors, view resolvers)

**Key Configuration Points**:
- `SpringConfig`: Component scans `fanyanzhi.service`, imports `MyBatisConfig` and `JdbcConfig`
- `MyBatisConfig`: Mapper scan on `fanyanzhi.mapper`, registers PageHelper interceptor
- `SpringMvcConfig`:
  - Component scans `fanyanzhi.controller`
  - Configures `CommonsMultipartResolver` (max 8MB uploads)
  - Registers `ResourcesInterceptor` for authorization
  - JSP view prefix: `/admin/`, suffix: `.jsp`

### Data Access Pattern

**MyBatis Interface + XML Mappers**:
- Mapper interfaces in `src/main/java/fanyanzhi/mapper/`
- XML implementations in `src/main/resources/fanyanzhi/mapper/`
- Type aliases configured for `fanyanzhi.entity` package
- PageHelper integrated for automatic pagination

### Authorization Model

**Session-based with Interceptor**:
- User stored in session as `USER_SESSION` attribute
- `ResourcesInterceptor` checks user role on every request:
  - **ADMIN role**: Full access to all endpoints
  - **Non-admin users**: Restricted to URLs in `ignoreUrl.properties` plus login/logout
  - Unauthenticated: Redirected to `/admin/login.jsp`

**Public endpoints** (from `ignoreUrl.properties`):
```
/logout, /selectNewbooks, /findById, /borrowBook, /search,
/searchBorrowed, /returnBook, /searchRecords
```

### Response Pattern

Controllers return `Result<T>` objects with:
- `success`: boolean operation status
- `message`: User-facing message
- `data`: Payload (optional)

Pagination uses `PageResult` with PageHelper integration.

### File Upload Handling

- User avatars: Handled by `UserController`, stored with paths in `user_avatar` column
- Book covers: Handled by `BookController`, stored with paths in `book_image` column
- Generic files: `FileController` with upload tracking in `files/files.json`
- Max upload size: 8MB (configured in `SpringMvcConfig`)

### Database Schema

**Core Tables**:
- `book`: Book catalog with status (0=available, 1=borrowed, 2=returning, 3=archived)
- `user`: Users with roles (ADMIN/regular) and status
- `record`: Borrowing history records
- `tag`, `book_tag`: Book tagging system (subject/document types)
- `t_stat_*`: Statistics aggregation tables (daily borrows, user stats, tag stats, status distribution)

**Key Domain Logic**:
- Book borrowing: Updates `book_status`, `book_borrower`, `book_borrowtime`, `book_returntime`
- Return workflow: User initiates → status=2 (returning) → Admin confirms → Creates `record` entry
- Statistics: Pre-aggregated in `t_stat_*` tables for dashboard performance

### Testing

Tests located in `src/test/java/`. Run with `mvn test`.

## Development Notes

### Adding New Features

**New Controller Endpoint**:
1. Add method to appropriate controller in `fanyanzhi.controller`
2. If accessible to non-admin, add URL pattern to `ignoreUrl.properties`
3. Return `Result<T>` for JSON or String for JSP view name

**New Database Entity**:
1. Create domain class in `fanyanzhi.domain`
2. Create mapper interface in `fanyanzhi.mapper`
3. Create XML mapper in `src/main/resources/fanyanzhi/mapper/`
4. Add service interface and implementation in `fanyanzhi.service`

**New Statistics**:
- Add DTO in `fanyanzhi.dto`
- Add query to `StatisticsMapper` interface and XML
- Aggregate tables follow pattern: `t_stat_*`

### Common Patterns

**Pagination**: Controllers use PageHelper - just call `PageHelper.startPage(pageNum, pageSize)` before mapper query.

**Transaction Management**: Service methods use `@Transactional` (enabled in `SpringConfig`).

**Static Resources**: CSS/JS/images excluded from interceptor in `SpringMvcConfig.addInterceptors()`.

### Known Configuration

- Java version: Targets Java 8 (note: Maven runs on Java 21 but compiles to Java 8 bytecode)
- Encoding: UTF-8 throughout (project, database connection, file uploads)
- Timezone: Asia/Shanghai (MySQL connection string)
- Session management: Servlet container default (no Spring Security)
