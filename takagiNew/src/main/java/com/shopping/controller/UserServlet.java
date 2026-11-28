package com.shopping.controller;

import com.shopping.model.User;
import com.shopping.service.UserService;
import com.shopping.service.impl.UserServiceImpl;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 用户控制器
 * 处理用户登录、注册、退出等请求
 */
@WebServlet("/user")
public class UserServlet extends HttpServlet {

    private UserService userService = new UserServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        if (action == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        switch (action) {
            case "logout":
                logout(req, resp);
                break;
            case "profile":
                // 显示用户资料页面
                req.getRequestDispatcher("/jsp/user/profile.jsp").forward(req, resp);
                break;
            default:
                resp.sendRedirect(req.getContextPath() + "/login.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        if (action == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        try {
            switch (action) {
                case "login":
                    login(req, resp);
                    break;
                case "register":
                    register(req, resp);
                    break;
                case "update":
                    updateProfile(req, resp);
                    break;
                case "changepwd":
                    changePassword(req, resp);
                    break;
                default:
                    resp.sendRedirect(req.getContextPath() + "/login.jsp");
            }
        } catch (Exception e) {
            HttpSession session = req.getSession();
            session.setAttribute("errorMsg", "操作失败: " + e.getMessage());

            if ("login".equals(action)) {
                resp.sendRedirect(req.getContextPath() + "/login.jsp");
            } else if ("register".equals(action)) {
                resp.sendRedirect(req.getContextPath() + "/register.jsp");
            } else {
                resp.sendRedirect(req.getContextPath() + "/error.jsp");
            }
        }
    }

    /**
     * 用户登录
     */
    private void login(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        HttpSession session = req.getSession();

        // 参数验证
        if (username == null || username.trim().isEmpty() ||
                password == null || password.trim().isEmpty()) {
            session.setAttribute("errorMsg", "用户名和密码不能为空");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        // 用户登录验证
        User user = userService.login(username.trim(), password.trim());

        if (user == null) {
            session.setAttribute("errorMsg", "用户名或密码错误");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        // 登录成功，保存用户信息到session
        session.setAttribute("user", user);
        session.setAttribute("userId", user.getUserId());
        session.setAttribute("username", user.getUsername());
        session.removeAttribute("errorMsg");

        // =====【交互效果触发点】=====
        // 登录成功音效和动画效果
        session.setAttribute("loginSuccess", "true");
        session.setAttribute("playLoginSound", "true");

        // 跳转到首页
        resp.sendRedirect(req.getContextPath() + "/index.jsp");
    }

    /**
     * 用户注册
     */
    private void register(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");
        String email = req.getParameter("email");
        String phone = req.getParameter("phone");

        HttpSession session = req.getSession();

        // 参数验证
        if (username == null || username.trim().isEmpty() ||
                password == null || password.trim().isEmpty() ||
                email == null || email.trim().isEmpty()) {
            session.setAttribute("errorMsg", "用户名、密码和邮箱不能为空");
            resp.sendRedirect(req.getContextPath() + "/register.jsp");
            return;
        }

        // 验证密码确认
        if (!password.equals(confirmPassword)) {
            session.setAttribute("errorMsg", "两次输入的密码不一致");
            resp.sendRedirect(req.getContextPath() + "/register.jsp");
            return;
        }

        // 创建用户对象
        User user = new User();
        user.setUsername(username.trim());
        user.setPassword(password.trim()); // Service层会加密
        user.setEmail(email.trim());

        if (phone != null && !phone.trim().isEmpty()) {
            user.setPhone(phone.trim());
        }

        // 用户注册
        boolean success = userService.register(user);

        if (!success) {
            session.setAttribute("errorMsg", "注册失败，请稍后重试");
            resp.sendRedirect(req.getContextPath() + "/register.jsp");
            return;
        }

        // 注册成功，自动登录
        session.setAttribute("user", user);
        session.setAttribute("userId", user.getUserId());
        session.setAttribute("username", user.getUsername());
        session.removeAttribute("errorMsg");

        // =====【交互效果触发点】=====
        // 注册成功特效
        session.setAttribute("registerSuccess", "true");
        session.setAttribute("playRegisterSound", "true");

        // 跳转到首页
        resp.sendRedirect(req.getContextPath() + "/index.jsp");
    }

    /**
     * 更新用户资料
     */
    private void updateProfile(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        HttpSession session = req.getSession();
        User currentUser = (User) session.getAttribute("user");

        if (currentUser == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String email = req.getParameter("email");
        String phone = req.getParameter("phone");

        // 更新用户信息
        currentUser.setEmail(email);
        currentUser.setPhone(phone);

        boolean success = userService.updateUser(currentUser);

        if (success) {
            session.setAttribute("user", currentUser);
            session.setAttribute("successMsg", "资料更新成功");
        } else {
            session.setAttribute("errorMsg", "资料更新失败");
        }

        resp.sendRedirect(req.getContextPath() + "/user?action=profile");
    }

    /**
     * 修改密码
     */
    private void changePassword(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        HttpSession session = req.getSession();
        User currentUser = (User) session.getAttribute("user");

        if (currentUser == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String oldPassword = req.getParameter("oldPassword");
        String newPassword = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        // 参数验证
        if (oldPassword == null || oldPassword.trim().isEmpty() ||
                newPassword == null || newPassword.trim().isEmpty()) {
            session.setAttribute("errorMsg", "密码不能为空");
            resp.sendRedirect(req.getContextPath() + "/user?action=profile");
            return;
        }

        // 验证新密码确认
        if (!newPassword.equals(confirmPassword)) {
            session.setAttribute("errorMsg", "两次输入的新密码不一致");
            resp.sendRedirect(req.getContextPath() + "/user?action=profile");
            return;
        }

        // 修改密码
        boolean success = userService.changePassword(
                currentUser.getUserId(), oldPassword, newPassword);

        if (success) {
            session.setAttribute("successMsg", "密码修改成功");
        } else {
            session.setAttribute("errorMsg", "密码修改失败，请检查原密码");
        }

        resp.sendRedirect(req.getContextPath() + "/user?action=profile");
    }

    /**
     * 用户退出
     */
    private void logout(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        HttpSession session = req.getSession();

        // =====【交互效果触发点】=====
        // 退出登录特效
        session.setAttribute("logoutEffect", "true");

        // 清除session
        session.invalidate();

        // 跳转到首页
        resp.sendRedirect(req.getContextPath() + "/index.jsp");
    }
}