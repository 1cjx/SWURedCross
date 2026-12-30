-- =============================================================================
-- “西小红”西南大学红十字会志愿服务管理系统 — 数据库初始化脚本 (MySQL 8.0)
-- Database: redcross
-- Character Set: utf8mb4
--
-- 说明：
-- 1. 本脚本依据项目全部 24 个实体类、MyBatis Mapper XML 与数据源元数据整理，
--    覆盖业务表、RBAC 权限表与 AI 对话记录表。
-- 2. 末尾包含最小可运行引导数据（部门/职称/岗位/菜单/默认管理员），
--    默认管理员学号为 222021321262020，初始密码为 123456，首次登录后请立即修改。
-- =============================================================================

CREATE DATABASE IF NOT EXISTS `redcross`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE `redcross`;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- -----------------------------------------------------------------------------
-- 1. 菜单权限表 (sys_menu)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_menu` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '菜单ID',
  `menu_name` varchar(50) NOT NULL COMMENT '菜单名称',
  `parent_id` bigint DEFAULT 0 COMMENT '父菜单ID',
  `order_num` int DEFAULT 0 COMMENT '显示顺序',
  `path` varchar(200) DEFAULT '' COMMENT '路由地址',
  `component` varchar(255) DEFAULT NULL COMMENT '组件路径',
  `is_frame` int DEFAULT 1 COMMENT '是否为外链（0是 1否）',
  `menu_type` char(1) DEFAULT '' COMMENT '菜单类型（M目录 C菜单 F按钮）',
  `visible` char(1) DEFAULT '0' COMMENT '菜单状态（0显示 1隐藏）',
  `status` char(1) DEFAULT '1' COMMENT '菜单状态（1正常 0停用）',
  `perms` varchar(100) DEFAULT NULL COMMENT '权限标识',
  `icon` varchar(100) DEFAULT '#' COMMENT '菜单图标',
  `create_by` bigint DEFAULT NULL COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` bigint DEFAULT NULL COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) DEFAULT '' COMMENT '备注',
  `del_flag` char(1) DEFAULT '0' COMMENT '删除标志（0代表存在 1代表删除）',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='菜单权限表';

-- -----------------------------------------------------------------------------
-- 2. 角色信息表 (sys_role)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_role` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '角色ID',
  `department_id` bigint DEFAULT NULL COMMENT '部门',
  `title_id` bigint NOT NULL COMMENT '职称',
  `role_key` varchar(100) NOT NULL COMMENT '角色权限字符串',
  `role_sort` int NOT NULL COMMENT '显示顺序',
  `status` char(1) NOT NULL DEFAULT '1' COMMENT '角色状态（1正常 0停用）',
  `del_flag` char(1) DEFAULT '0' COMMENT '删除标志（0代表存在 1代表删除）',
  `create_by` bigint DEFAULT NULL COMMENT '创建者',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_by` bigint DEFAULT NULL COMMENT '更新者',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色信息表';

-- -----------------------------------------------------------------------------
-- 3. 角色和菜单关联表 (sys_role_menu)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_role_menu` (
  `role_id` bigint NOT NULL COMMENT '角色ID',
  `menu_id` bigint NOT NULL COMMENT '菜单ID',
  PRIMARY KEY (`role_id`, `menu_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色和菜单关联表';

-- -----------------------------------------------------------------------------
-- 4. 用户批量导入记录表 (sys_user_import_record)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_user_import_record` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `all_num` bigint DEFAULT NULL,
  `succeed_num` bigint DEFAULT NULL,
  `fail_num` bigint DEFAULT NULL,
  `create_time` datetime DEFAULT NULL,
  `create_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户批量导入记录表';

-- -----------------------------------------------------------------------------
-- 5. 用户批量导入明细表 (sys_user_import_detail)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_user_import_detail` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint DEFAULT NULL,
  `record_id` bigint DEFAULT NULL,
  `name` varchar(64) DEFAULT NULL,
  `sex` char(1) DEFAULT NULL,
  `college_name` varchar(64) DEFAULT NULL,
  `phone_number` varchar(64) DEFAULT NULL,
  `qq` varchar(64) DEFAULT NULL,
  `email` varchar(64) DEFAULT NULL,
  `title_name` varchar(256) DEFAULT NULL,
  `department_name` varchar(256) DEFAULT NULL,
  `status` char(1) DEFAULT NULL COMMENT '0失败1成功',
  `reason` varchar(64) DEFAULT NULL,
  `create_time` datetime DEFAULT NULL,
  `create_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `record_id` (`record_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户批量导入明细表';

-- -----------------------------------------------------------------------------
-- 6. AI 对话会话表 (sys_chat_session)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_chat_session` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '会话ID',
  `user_id` bigint NOT NULL COMMENT '所属用户学号',
  `name` varchar(255) DEFAULT NULL COMMENT '会话名称',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_chat_session_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='AI对话会话表';

-- -----------------------------------------------------------------------------
-- 7. AI 对话消息内容表 (sys_chat_role_content)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_chat_role_content` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '消息ID',
  `role` varchar(32) NOT NULL COMMENT '角色（user/assistant）',
  `content` longtext COMMENT '消息内容',
  `session_id` bigint NOT NULL COMMENT '会话ID',
  PRIMARY KEY (`id`),
  KEY `idx_chat_role_content_session_id` (`session_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='AI对话历史记录表';

-- -----------------------------------------------------------------------------
-- 8. AI 对话随机推荐问题表 (sys_chat_random_question)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sys_chat_random_question` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '问题ID',
  `content` varchar(512) NOT NULL COMMENT '问题内容',
  `img_path` varchar(128) DEFAULT NULL COMMENT '图标名（对应前端 icons/png 目录文件名）',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='AI对话随机推荐问题表';

-- -----------------------------------------------------------------------------
-- 9. 学院表 (t_college)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_college` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '学院id',
  `name` varchar(256) DEFAULT NULL COMMENT '学院名',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学院表';

-- -----------------------------------------------------------------------------
-- 10. 部门表 (t_department)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_department` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '部门号',
  `name` varchar(64) DEFAULT NULL COMMENT '部门名',
  `status` char(1) DEFAULT '1',
  `create_by` bigint DEFAULT NULL,
  `create_time` datetime DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `del_flag` int DEFAULT 0 COMMENT '删除标志（0代表未删除，1代表已删除）',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='部门表';

-- -----------------------------------------------------------------------------
-- 11. 职称表 (t_title)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_title` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(64) DEFAULT NULL,
  `status` char(1) DEFAULT '1',
  `create_time` datetime DEFAULT NULL,
  `create_by` bigint DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `del_flag` char(1) DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='职称表';

-- -----------------------------------------------------------------------------
-- 12. 用户表 (t_user)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_user` (
  `id` bigint NOT NULL COMMENT '学号作为用户唯一标识',
  `password` varchar(64) DEFAULT NULL COMMENT '密码',
  `name` varchar(64) DEFAULT NULL COMMENT '姓名',
  `phone_number` varchar(32) DEFAULT NULL COMMENT '手机号',
  `sex` char(1) DEFAULT NULL COMMENT '用户性别(0未知,1男,2女)',
  `qq` varchar(32) DEFAULT NULL COMMENT 'qq号',
  `openid` varchar(256) DEFAULT NULL COMMENT '微信openid,绑定微信用户',
  `type` char(1) DEFAULT '0' COMMENT '1为可访问后台',
  `need` char(1) DEFAULT NULL COMMENT '0为录入时长,1为开具证明',
  `email` varchar(64) DEFAULT NULL COMMENT '电子邮箱',
  `avatar` varchar(256) DEFAULT NULL COMMENT '头像路径',
  `college_id` bigint DEFAULT NULL COMMENT '所属学院id',
  `department_id` bigint DEFAULT NULL COMMENT '所属部门id',
  `title_id` bigint NOT NULL COMMENT '职称',
  `registerdate` date DEFAULT NULL COMMENT '注册日期',
  `status` char(1) DEFAULT '1',
  `is_bind` char(1) DEFAULT '0',
  `lastlogindate` date DEFAULT NULL COMMENT '最后登录日期',
  `create_by` bigint DEFAULT NULL,
  `create_time` datetime DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `college_id` (`college_id`),
  KEY `department_id` (`department_id`),
  KEY `title` (`title_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户表';

-- -----------------------------------------------------------------------------
-- 13. 活动分类表 (t_category)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_category` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(64) DEFAULT NULL COMMENT '分类类型',
  `description` longtext COMMENT '描述',
  `status` char(1) DEFAULT '1' COMMENT '状态(0停用,1正常)',
  `create_by` bigint DEFAULT NULL,
  `create_time` datetime DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `del_flag` int DEFAULT 0 COMMENT '删除标志（0代表未删除，1代表已删除）',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='活动分类表';

-- -----------------------------------------------------------------------------
-- 14. 活动地点表 (t_location)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_location` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(64) NOT NULL COMMENT '地点名',
  `longitude` double NOT NULL,
  `latitude` double NOT NULL,
  `status` char(1) DEFAULT '1' COMMENT '状态(0停用,1正常)',
  `create_by` bigint DEFAULT NULL,
  `create_time` datetime DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='活动地点表';

-- -----------------------------------------------------------------------------
-- 15. 时间段表 (t_time_slot)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_time_slot` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `begin_time` varchar(32) DEFAULT NULL COMMENT '起始时间',
  `end_time` varchar(32) DEFAULT NULL COMMENT '结束时间',
  `status` char(1) DEFAULT '1' COMMENT '状态(0停用,1正常)',
  `create_by` bigint DEFAULT NULL,
  `create_time` datetime DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `del_flag` int DEFAULT 0 COMMENT '删除标志（0代表未删除，1代表已删除）',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='时间段表';

-- -----------------------------------------------------------------------------
-- 16. 岗位表 (t_post)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_post` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '岗位id',
  `name` varchar(64) DEFAULT NULL COMMENT '岗位名',
  `description` longtext,
  `category_id` bigint DEFAULT 0 COMMENT '0为通用',
  `status` char(1) DEFAULT '1',
  `create_by` bigint DEFAULT NULL,
  `create_time` datetime DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `del_flag` int DEFAULT 0 COMMENT '删除标志（0代表未删除，1代表已删除）',
  `sort_priority` bigint DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位表';

-- -----------------------------------------------------------------------------
-- 17. 活动表 (t_activity)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_activity` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '活动id',
  `name` varchar(128) NOT NULL COMMENT '活动名',
  `theme` varchar(64) DEFAULT NULL COMMENT '活动主题',
  `category_id` bigint DEFAULT NULL COMMENT '活动分类id',
  `status` char(1) DEFAULT '1' COMMENT '0为不可报名1为可报名',
  `allowed_department_id` bigint DEFAULT 0 COMMENT '-1表示允许所有人查看0表示允许所有部门的人参与',
  `begin_date` date NOT NULL COMMENT '活动开始日期',
  `end_date` date NOT NULL COMMENT '活动结束日期',
  `create_by` bigint DEFAULT NULL,
  `create_time` datetime DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `del_flag` int DEFAULT 0 COMMENT '删除标志（0代表未删除，1代表已删除）',
  PRIMARY KEY (`id`),
  KEY `category_id` (`category_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='志愿活动表';

-- -----------------------------------------------------------------------------
-- 18. 活动班次类型表 (t_activity_assignment_type)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_activity_assignment_type` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(64) DEFAULT NULL COMMENT '活动班次类型名',
  `description` varchar(256) DEFAULT NULL COMMENT '描述',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='活动班次类型表';

-- -----------------------------------------------------------------------------
-- 19. 活动班次安排表 (t_activity_assignment)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_activity_assignment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '安排id',
  `activity_id` bigint DEFAULT NULL COMMENT '活动id',
  `time_slot_id` bigint DEFAULT NULL COMMENT '时间段id',
  `location_id` bigint DEFAULT NULL COMMENT '地点id',
  `time` date DEFAULT NULL COMMENT '排班时间',
  `status` char(1) DEFAULT '1' COMMENT '0为不展示,1为展示',
  `type_id` bigint DEFAULT NULL COMMENT '排班类型id',
  `qr_code_url` varchar(64) DEFAULT NULL,
  `create_time` datetime DEFAULT NULL,
  `update_by` bigint DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `del_flag` int DEFAULT 0 COMMENT '删除标志（0代表未删除，1代表已删除）',
  `group_account` varchar(32) DEFAULT NULL,
  `create_by` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `activity_id` (`activity_id`),
  KEY `time_slot_id` (`time_slot_id`),
  KEY `location_id` (`location_id`),
  KEY `type_id` (`type_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='活动班次安排表';

-- -----------------------------------------------------------------------------
-- 20. 岗位班次关联表 (t_post_assignment)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_post_assignment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `activity_assignment_id` bigint DEFAULT NULL COMMENT '班次id',
  `post_id` bigint DEFAULT NULL COMMENT '岗位id',
  `people_number` bigint DEFAULT NULL COMMENT '所需人数',
  `allowed_department_id` bigint DEFAULT 0 COMMENT '为0表示没有限制',
  `allowed_title_id` bigint DEFAULT 0 COMMENT '为0表示没有限制',
  PRIMARY KEY (`id`),
  KEY `t_post_assignment_ibfk_1` (`activity_assignment_id`),
  KEY `t_post_assignment_ibfk_2` (`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='岗位班次关联表';

-- -----------------------------------------------------------------------------
-- 21. 志愿者排班报名表 (t_scheduled)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_scheduled` (
  `post_assignment_id` bigint NOT NULL COMMENT '岗位信息id',
  `user_id` bigint NOT NULL COMMENT '用户id',
  `is_send_email` char(1) DEFAULT '0' COMMENT '0表示未发送 1表示已发送',
  `create_time` datetime DEFAULT NULL COMMENT '报名时间',
  PRIMARY KEY (`post_assignment_id`, `user_id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='志愿者排班报名表';

-- -----------------------------------------------------------------------------
-- 22. 签到发起表 (t_sign_in)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_sign_in` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '签到id',
  `assignment_id` bigint DEFAULT NULL COMMENT '对应排班id',
  `expire_time` datetime DEFAULT NULL COMMENT '签到结束时间',
  `type` char(1) DEFAULT NULL COMMENT '1签到2考勤3签退',
  `status` char(1) DEFAULT '1' COMMENT '是否过期 0为过期',
  `create_by` bigint DEFAULT NULL,
  `create_time` datetime DEFAULT NULL,
  `del_flag` int DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `assignment_id` (`assignment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='签到发起表';

-- -----------------------------------------------------------------------------
-- 23. 志愿者签到记录表 (t_signin_user)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_signin_user` (
  `assignment_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `sign_in_time` datetime DEFAULT NULL,
  `mid_time` datetime DEFAULT NULL,
  `sign_out_time` datetime DEFAULT NULL,
  `sign_in_count` bigint DEFAULT NULL COMMENT '计算签到次数',
  PRIMARY KEY (`assignment_id`, `user_id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='志愿者签到记录表';

-- -----------------------------------------------------------------------------
-- 24. 志愿时长记录表 (t_volunteer_record)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `t_volunteer_record` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `activity_assignment_id` bigint DEFAULT NULL,
  `user_id` bigint DEFAULT NULL,
  `volunteer_time` double DEFAULT NULL,
  `reason` varchar(256) DEFAULT NULL,
  `status` char(1) DEFAULT '1',
  PRIMARY KEY (`id`),
  KEY `activity_assignment_id` (`activity_assignment_id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='志愿时长记录表';

-- =============================================================================
-- 最小可运行初始化引导数据（代码中存在固定 ID / 常量依赖）
-- =============================================================================

-- 示例学院（与学号第 7-9 位学院编号对应）
INSERT IGNORE INTO `t_college` (`id`, `name`) VALUES
  (321, '计算机与信息科学学院');

-- 基础部门：id=8 对应主席团（PostMapper.xml 依赖），id=9 对应会外志愿者（SystemConstants.OUT_DEPARTMENT）
INSERT IGNORE INTO `t_department` (`id`, `name`, `status`, `del_flag`, `create_time`) VALUES
  (1, '组织部', '1', 0, NOW()),
  (8, '主席团', '1', 0, NOW()),
  (9, '会外志愿者', '1', 0, NOW());

-- 基础职称：id=1/2 对应会长/副会长（PostMapper.xml 依赖），id=6 对应志愿者（SystemConstants.ROLE_IS_VOLUNTEER）
INSERT IGNORE INTO `t_title` (`id`, `name`, `status`, `del_flag`, `create_time`) VALUES
  (1, '会长', '1', '0', NOW()),
  (2, '副会长', '1', '0', NOW()),
  (6, '志愿者', '1', '0', NOW());

-- 通用负责人岗位（SystemConstants.IS_LEADER = "负责人"）
INSERT IGNORE INTO `t_post` (`id`, `name`, `description`, `category_id`, `status`, `del_flag`, `sort_priority`, `create_time`) VALUES
  (1, '负责人', '活动班次负责人，负责现场考勤与签到管理', 0, '1', 0, 100, NOW());

-- 活动班次类型
INSERT IGNORE INTO `t_activity_assignment_type` (`id`, `name`, `description`) VALUES
  (1, '常规班次', '常规志愿服务班次'),
  (2, '应急救护', '应急救护志愿服务班次');

-- AI 助手示例推荐问题（img_path 对应 front-admin/src/assets/icons/png/*.png）
INSERT IGNORE INTO `sys_chat_random_question` (`id`, `content`, `img_path`) VALUES
  (1, '红十字精神是什么？', 'spirit'),
  (2, '如何成为一名红十字志愿者？', 'volunteer'),
  (3, '应急救护的基本原则有哪些？', 'yjjh'),
  (4, 'AED 自动体外除颤器如何使用？', 'aed');

-- 默认超级管理员角色
INSERT IGNORE INTO `sys_role` (`id`, `department_id`, `title_id`, `role_key`, `role_sort`, `status`, `del_flag`, `create_time`, `remark`) VALUES
  (1, 8, 1, 'admin', 1, '1', '0', NOW(), '超级管理员');

-- 后台菜单与按钮权限（与 front-admin/src/views 和后端 @PreAuthorize 一致）
INSERT IGNORE INTO `sys_menu` (`id`, `menu_name`, `parent_id`, `order_num`, `path`, `component`, `is_frame`, `menu_type`, `visible`, `status`, `perms`, `icon`, `del_flag`, `create_time`) VALUES
  -- 一级目录 / 菜单
  (1, '内容管理', 0, 1, 'content', NULL, 1, 'M', '0', '1', '', 'Content', '0', NOW()),
  (2, '系统管理', 0, 2, 'system', NULL, 1, 'M', '0', '1', '', 'system', '0', NOW()),
  (3, 'AI 助手', 0, 3, 'aiChat', 'aiChat/index', 1, 'C', '0', '1', 'content:chat:queryActvity', 'ai-chat', '0', NOW()),

  -- 内容管理子菜单
  (101, '活动管理', 1, 1, 'activity', 'content/activity/index', 1, 'C', '0', '1', 'content:activity:query', 'Activity', '0', NOW()),
  (102, '活动发布', 1, 2, 'activity/release', 'content/activity/release/index', 1, 'C', '1', '1', 'content:activity:add', 'edit', '0', NOW()),
  (103, '分类管理', 1, 3, 'category', 'content/category/index', 1, 'C', '0', '1', 'content:category:query', 'Category', '0', NOW()),
  (104, '部门管理', 1, 4, 'department', 'content/department/index', 1, 'C', '0', '1', 'content:department:query', 'Department', '0', NOW()),
  (105, '地点管理', 1, 5, 'location', 'content/location/index', 1, 'C', '0', '1', 'content:location:query', 'Location', '0', NOW()),
  (106, '岗位管理', 1, 6, 'post', 'content/post/index', 1, 'C', '0', '1', 'content:post:query', 'Post', '0', NOW()),
  (107, '签到管理', 1, 7, 'signIn', 'content/signIn/index', 1, 'C', '0', '1', 'content:signIn:query', 'signIn', '0', NOW()),
  (108, '时间段管理', 1, 8, 'timeSlot', 'content/timeSlot/index', 1, 'C', '0', '1', 'content:timeSlot:query', 'timeSlot', '0', NOW()),

  -- 系统管理子菜单
  (201, '用户管理', 2, 1, 'user', 'system/user/index', 1, 'C', '0', '1', 'system:user:query', 'user', '0', NOW()),
  (202, '角色管理', 2, 2, 'role', 'system/role/index', 1, 'C', '0', '1', 'system:role:query', 'peoples', '0', NOW()),
  (203, '菜单管理', 2, 3, 'menu', 'system/menu/index', 1, 'C', '0', '1', 'system:menu:query', 'tree-table', '0', NOW()),

  -- 按钮权限 (F)
  (1011, '活动查询', 101, 1, '', NULL, 1, 'F', '0', '1', 'content:activity:query', '#', '0', NOW()),
  (1012, '活动详情', 101, 2, '', NULL, 1, 'F', '0', '1', 'content:activity:getDetail', '#', '0', NOW()),
  (1013, '活动发布', 101, 3, '', NULL, 1, 'F', '0', '1', 'content:activity:add', '#', '0', NOW()),
  (1014, '活动编辑', 101, 4, '', NULL, 1, 'F', '0', '1', 'content:activity:edit', '#', '0', NOW()),
  (1015, '活动删除', 101, 5, '', NULL, 1, 'F', '0', '1', 'content:activity:remove', '#', '0', NOW()),
  (1016, '活动状态修改', 101, 6, '', NULL, 1, 'F', '0', '1', 'content:activity:changeStatus', '#', '0', NOW()),
  (1031, '分类查询', 103, 1, '', NULL, 1, 'F', '0', '1', 'content:category:query', '#', '0', NOW()),
  (1032, '分类新增', 103, 2, '', NULL, 1, 'F', '0', '1', 'content:category:add', '#', '0', NOW()),
  (1033, '分类修改', 103, 3, '', NULL, 1, 'F', '0', '1', 'content:category:edit', '#', '0', NOW()),
  (1034, '分类删除', 103, 4, '', NULL, 1, 'F', '0', '1', 'content:category:remove', '#', '0', NOW()),
  (1041, '部门查询', 104, 1, '', NULL, 1, 'F', '0', '1', 'content:department:query', '#', '0', NOW()),
  (1042, '部门新增', 104, 2, '', NULL, 1, 'F', '0', '1', 'content:department:add', '#', '0', NOW()),
  (1043, '部门修改', 104, 3, '', NULL, 1, 'F', '0', '1', 'content:department:edit', '#', '0', NOW()),
  (1044, '部门状态修改', 104, 4, '', NULL, 1, 'F', '0', '1', 'content:department:changeStatus', '#', '0', NOW()),
  (1045, '部门删除', 104, 5, '', NULL, 1, 'F', '0', '1', 'content:department:remove', '#', '0', NOW()),
  (1051, '地点查询', 105, 1, '', NULL, 1, 'F', '0', '1', 'content:location:query', '#', '0', NOW()),
  (1052, '地点新增', 105, 2, '', NULL, 1, 'F', '0', '1', 'content:location:add', '#', '0', NOW()),
  (1053, '地点修改', 105, 3, '', NULL, 1, 'F', '0', '1', 'content:location:edit', '#', '0', NOW()),
  (1054, '地点状态修改', 105, 4, '', NULL, 1, 'F', '0', '1', 'content:location:changeStatus', '#', '0', NOW()),
  (1055, '地点删除', 105, 5, '', NULL, 1, 'F', '0', '1', 'content:location:remove', '#', '0', NOW()),
  (1061, '岗位查询', 106, 1, '', NULL, 1, 'F', '0', '1', 'content:post:query', '#', '0', NOW()),
  (1062, '岗位新增', 106, 2, '', NULL, 1, 'F', '0', '1', 'content:post:add', '#', '0', NOW()),
  (1063, '岗位修改', 106, 3, '', NULL, 1, 'F', '0', '1', 'content:post:edit', '#', '0', NOW()),
  (1064, '岗位状态修改', 106, 4, '', NULL, 1, 'F', '0', '1', 'content:post:changeStatus', '#', '0', NOW()),
  (1065, '岗位删除', 106, 5, '', NULL, 1, 'F', '0', '1', 'content:post:remove', '#', '0', NOW()),
  (1071, '签到查询', 107, 1, '', NULL, 1, 'F', '0', '1', 'content:signIn:query', '#', '0', NOW()),
  (1072, '签到导出', 107, 2, '', NULL, 1, 'F', '0', '1', 'content:signIn:export', '#', '0', NOW()),
  (1081, '时间段查询', 108, 1, '', NULL, 1, 'F', '0', '1', 'content:timeSlot:query', '#', '0', NOW()),
  (1082, '时间段新增', 108, 2, '', NULL, 1, 'F', '0', '1', 'content:timeSlot:add', '#', '0', NOW()),
  (1083, '时间段修改', 108, 3, '', NULL, 1, 'F', '0', '1', 'content:timeSlot:edit', '#', '0', NOW()),
  (1084, '时间段删除', 108, 4, '', NULL, 1, 'F', '0', '1', 'content:timeSlot:remove', '#', '0', NOW()),
  (2011, '用户查询', 201, 1, '', NULL, 1, 'F', '0', '1', 'system:user:query', '#', '0', NOW()),
  (2012, '用户新增', 201, 2, '', NULL, 1, 'F', '0', '1', 'system:user:add', '#', '0', NOW()),
  (2013, '用户修改', 201, 3, '', NULL, 1, 'F', '0', '1', 'system:user:edit', '#', '0', NOW()),
  (2014, '用户导入', 201, 4, '', NULL, 1, 'F', '0', '1', 'system:user:import', '#', '0', NOW()),
  (2015, '用户导出', 201, 5, '', NULL, 1, 'F', '0', '1', 'system:user:export', '#', '0', NOW()),
  (2016, '导入记录查询', 201, 6, '', NULL, 1, 'F', '0', '1', 'system:user:queryImport', '#', '0', NOW()),
  (2017, '用户删除', 201, 7, '', NULL, 1, 'F', '0', '1', 'system:user:remove', '#', '0', NOW()),
  (2021, '角色查询', 202, 1, '', NULL, 1, 'F', '0', '1', 'system:role:query', '#', '0', NOW()),
  (2022, '角色新增', 202, 2, '', NULL, 1, 'F', '0', '1', 'system:role:add', '#', '0', NOW()),
  (2023, '角色修改', 202, 3, '', NULL, 1, 'F', '0', '1', 'system:role:edit', '#', '0', NOW()),
  (2024, '角色状态修改', 202, 4, '', NULL, 1, 'F', '0', '1', 'system:role:changeStatus', '#', '0', NOW()),
  (2025, '角色删除', 202, 5, '', NULL, 1, 'F', '0', '1', 'system:role:remove', '#', '0', NOW()),
  (2031, '菜单查询', 203, 1, '', NULL, 1, 'F', '0', '1', 'system:menu:query', '#', '0', NOW()),
  (2032, '菜单新增', 203, 2, '', NULL, 1, 'F', '0', '1', 'system:menu:add', '#', '0', NOW()),
  (2033, '菜单修改', 203, 3, '', NULL, 1, 'F', '0', '1', 'system:menu:edit', '#', '0', NOW()),
  (2034, '菜单删除', 203, 4, '', NULL, 1, 'F', '0', '1', 'system:menu:remove', '#', '0', NOW()),
  (3001, 'AI聊天查询活动', 3, 1, '', NULL, 1, 'F', '0', '1', 'content:chat:queryActvity', '#', '0', NOW());

-- 将全部初始菜单绑定给超级管理员角色
INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT 1, `id` FROM `sys_menu`;

-- 初始超级管理员账号（学号 222021321262020 与 SecurityUtils.isAdmin() 保持一致）
-- 初始密码：123456（BCrypt 加密），生产部署后请务必修改密码！
INSERT IGNORE INTO `t_user`
  (`id`, `password`, `name`, `phone_number`, `sex`, `qq`, `type`, `need`, `email`, `avatar`, `college_id`, `department_id`, `title_id`, `registerdate`, `status`, `is_bind`, `create_time`)
VALUES
  (222021321262020, '$2a$10$RFqVQIUr49KMxNMWGu8ViOwNNz7UQqdtFf7kv9T7lUIFk9zRcZo0u', '系统管理员', '13800000000', '0', '10000', '1', '0', 'admin@example.com', '', 321, 8, 1, CURDATE(), '1', '0', NOW());

SET FOREIGN_KEY_CHECKS = 1;
