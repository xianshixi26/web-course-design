<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>错误页面</title>
    <link rel="stylesheet" href="<%= contextPath %>/css/style.css">
</head>
<body>
<div style="text-align: center; padding: 50px;">
    <h1>抱歉，页面出现错误</h1>
    <p>${errorMessage}</p>
    <p><a href="<%= contextPath %>/index.jsp">返回首页</a></p>
</div>
</body>
</html>