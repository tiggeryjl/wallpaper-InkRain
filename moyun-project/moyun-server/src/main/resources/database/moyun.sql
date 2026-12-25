CREATE DATABASE IF NOT EXISTS moyun;

USE moyun;

-- 一、系统与权限
-- 1. 用户表
CREATE TABLE IF NOT EXISTS sys_user
(
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    username            VARCHAR(50)     NOT NULL COMMENT '用户名（唯一，用于登录与列表展示）',
    email               VARCHAR(120)    NOT NULL COMMENT '邮箱（唯一，用于登录、找回密码与通知）',
    password            VARCHAR(255)    NOT NULL DEFAULT '' COMMENT '密码（Argon2id 慢哈希，盐编码在哈希串内）',
    salt                VARCHAR(255)    NOT NULL DEFAULT '' COMMENT '盐值',
    nickname            VARCHAR(50)              DEFAULT NULL COMMENT '昵称（展示名，可与用户名不同）',
    avatar_image        VARCHAR(500)             DEFAULT NULL COMMENT '头像地址',
    bg_image            VARCHAR(500)             DEFAULT NULL COMMENT '自定义个性背景图片',
    signature           VARCHAR(200)             DEFAULT NULL COMMENT '个性签名（个人主页展示）',
    phone               VARCHAR(20)              DEFAULT NULL COMMENT '手机号（找回密码、短信通知）',
    upload_count        INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '累计上传并发布成功的壁纸数',
    status              TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1正常 0已禁用',
    email_verified      TINYINT         NOT NULL DEFAULT 0 COMMENT '邮箱是否已验证：1是 0否',
    phone_verified      TINYINT         NOT NULL DEFAULT 0 COMMENT '手机号是否已验证：1是 0否',
    register_source     VARCHAR(20)     NOT NULL DEFAULT 'web' COMMENT '注册来源：web 网页 app 客户端 admin 后台创建',
    register_ip         VARCHAR(64)              DEFAULT NULL COMMENT '注册 IP',
    last_login_ip       VARCHAR(64)              DEFAULT NULL COMMENT '最近登录 IP',
    last_login_location VARCHAR(100)             DEFAULT NULL COMMENT '最近登录归属地（IP 解析结果）',
    last_login_at       DATETIME                 DEFAULT NULL COMMENT '最近登录时间',
    last_login_device   VARCHAR(100)             DEFAULT NULL COMMENT '最近登录设备/浏览器',
    password_updated_at DATETIME                 DEFAULT NULL COMMENT '密码最后修改时间（超过 90 天可强制改密）',
    login_fail_count    INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '连续登录失败次数（达到阈值锁定）',
    locked_until        DATETIME                 DEFAULT NULL COMMENT '锁定截止时间（NULL 为未锁定）',
    created_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
    updated_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at          DATETIME                 DEFAULT NULL COMMENT '删除时间（回收站，NULL 为未删除）',
    PRIMARY KEY (id),
    UNIQUE KEY uk_username (username),
    UNIQUE KEY uk_email (email),
    KEY idx_status (status),
    KEY idx_created_at (created_at),
    KEY idx_last_login_at (last_login_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '用户表';

-- 2. 用户隐私设置表
CREATE TABLE IF NOT EXISTS sys_user_privacy
(
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id         BIGINT UNSIGNED NOT NULL COMMENT '用户ID（关联 sys_user.id，唯一）',
    public_profile  TINYINT         NOT NULL DEFAULT 1 COMMENT '公开个人主页：1是 0否',
    show_posts      TINYINT         NOT NULL DEFAULT 1 COMMENT '公开我的帖子：1是 0否',
    show_likes      TINYINT         NOT NULL DEFAULT 1 COMMENT '公开我的喜欢：1是 0否',
    show_favorites  TINYINT         NOT NULL DEFAULT 1 COMMENT '公开我的收藏：1是 0否',
    show_following  TINYINT         NOT NULL DEFAULT 1 COMMENT '公开关注列表：1是 0否',
    show_followers  TINYINT         NOT NULL DEFAULT 1 COMMENT '公开粉丝列表：1是 0否',
    show_last_login TINYINT         NOT NULL DEFAULT 1 COMMENT '显示最近登录时间：1是 0否',
    allow_message   TINYINT         NOT NULL DEFAULT 1 COMMENT '允许私信：1是 0否',
    allow_comment   TINYINT         NOT NULL DEFAULT 1 COMMENT '允许评论我的内容：1是 0否',
    allow_download  TINYINT         NOT NULL DEFAULT 1 COMMENT '允许下载我的原创壁纸：1是 0否',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_id (user_id)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '用户隐私设置表';

-- 3. 角色表
CREATE TABLE IF NOT EXISTS sys_role
(
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '角色ID',
    name        VARCHAR(50)     NOT NULL COMMENT '角色名称（角色权限页列表）',
    code        VARCHAR(50)     NOT NULL COMMENT '角色标识（如 super_admin / reviewer / creator）',
    description VARCHAR(255)             DEFAULT NULL COMMENT '角色描述（列表「描述」列）',
    type        TINYINT         NOT NULL DEFAULT 2 COMMENT '角色类型：1系统内置 2业务角色（创作者/审核员等）',
    data_scope  TINYINT         NOT NULL DEFAULT 2 COMMENT '数据范围：1全部 2本人 3本部门 4自定义',
    builtin     TINYINT         NOT NULL DEFAULT 0 COMMENT '是否内置：1内置不可删除 0自定义',
    status      TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用 0禁用',
    sort        INT             NOT NULL DEFAULT 0 COMMENT '排序值（越小越靠前）',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_code (code),
    KEY idx_status (status)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '角色表';

-- 4. 权限表
CREATE TABLE IF NOT EXISTS sys_permission
(
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '权限ID',
    parent_id  BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '上级权限ID，0为顶级',
    name       VARCHAR(50)     NOT NULL COMMENT '权限名称（如：壁纸列表、删除按钮）',
    code       VARCHAR(100)    NOT NULL COMMENT '权限标识（如 wallpaper:delete）',
    type       TINYINT         NOT NULL DEFAULT 1 COMMENT '类型：1菜单 2按钮 3接口',
    path       VARCHAR(200)             DEFAULT NULL COMMENT '前端路由地址（菜单类型使用）',
    component  VARCHAR(200)             DEFAULT NULL COMMENT '前端组件路径（菜单类型使用）',
    redirect   VARCHAR(200)             DEFAULT NULL COMMENT '重定向地址（目录类型菜单使用）',
    icon       VARCHAR(50)              DEFAULT NULL COMMENT '图标标识（对应前端图标库名称）',
    hidden     TINYINT         NOT NULL DEFAULT 0 COMMENT '是否隐藏菜单：1隐藏 0显示',
    keep_alive TINYINT         NOT NULL DEFAULT 0 COMMENT '是否缓存页面：1是 0否',
    external   TINYINT         NOT NULL DEFAULT 0 COMMENT '是否外链：1是 0否',
    sort       INT             NOT NULL DEFAULT 0 COMMENT '排序值',
    status     TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用 0禁用',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_code (code),
    KEY idx_parent_id (parent_id),
    KEY idx_type_status (type, status)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '权限表（菜单/按钮/接口）';

-- 5. 用户-角色表
CREATE TABLE IF NOT EXISTS sys_user_role
(
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id    BIGINT UNSIGNED NOT NULL COMMENT '用户ID（关联 sys_user.id）',
    role_id    BIGINT UNSIGNED NOT NULL COMMENT '角色ID（关联 sys_role.id）',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '分配时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_role (user_id, role_id),
    KEY idx_role_id (role_id)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '用户-角色表';

-- 6. 角色-权限表
CREATE TABLE IF NOT EXISTS sys_role_permission
(
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    role_id       BIGINT UNSIGNED NOT NULL COMMENT '角色ID（关联 sys_role.id）',
    permission_id BIGINT UNSIGNED NOT NULL COMMENT '权限ID（关联 sys_permission.id）',
    created_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '授权时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_role_permission (role_id, permission_id),
    KEY idx_permission_id (permission_id)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '角色-权限表';

-- 7. 字典类型表
CREATE TABLE IF NOT EXISTS sys_dict_type
(
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '字典类型ID',
    dict_name  VARCHAR(50)     NOT NULL COMMENT '字典名称（如：壁纸状态）',
    dict_code  VARCHAR(50)     NOT NULL COMMENT '字典编码（如 wallpaper_status）',
    status     TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用 0停用',
    remark     VARCHAR(255)             DEFAULT NULL COMMENT '备注',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_dict_code (dict_code)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '字典类型表';

-- 8. 字典项表
CREATE TABLE IF NOT EXISTS sys_dict_item
(
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '字典项ID',
    dict_code  VARCHAR(50)     NOT NULL COMMENT '所属字典编码（关联 sys_dict_type.dict_code）',
    label      VARCHAR(50)     NOT NULL COMMENT '显示文本（如：已发布）',
    item_value VARCHAR(50)     NOT NULL COMMENT '实际值（如：1 或 published）',
    tag_type   VARCHAR(20)              DEFAULT 'info' COMMENT '标签样式：success/warning/danger/info（后台状态标签配色）',
    sort       INT             NOT NULL DEFAULT 0 COMMENT '排序值',
    status     TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用 0停用',
    remark     VARCHAR(255)             DEFAULT NULL COMMENT '备注',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_dict_value (dict_code, item_value),
    KEY idx_dict_code (dict_code)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '字典项表';

-- 9. 系统配置表
CREATE TABLE IF NOT EXISTS sys_config
(
    id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '配置ID',
    config_key   VARCHAR(100)    NOT NULL COMMENT '配置键（唯一，如 upload.max_image_size）',
    config_value TEXT COMMENT '配置值（统一字符串存储，按 type 解析）',
    type         VARCHAR(20)     NOT NULL DEFAULT 'string' COMMENT '值类型：string number boolean json',
    group_key    VARCHAR(30)     NOT NULL DEFAULT 'site' COMMENT '分组：site upload theme security',
    name         VARCHAR(100)    NOT NULL COMMENT '配置名称（后台中文展示）',
    remark       VARCHAR(255)             DEFAULT NULL COMMENT '配置说明（后台提示文案）',
    builtin      TINYINT         NOT NULL DEFAULT 0 COMMENT '是否内置：1内置不可删除 0自定义',
    encrypted    TINYINT         NOT NULL DEFAULT 0 COMMENT '是否敏感配置（密钥等）：1是 0否',
    sort         INT             NOT NULL DEFAULT 0 COMMENT '同组内排序值',
    updated_by   BIGINT UNSIGNED          DEFAULT NULL COMMENT '最后修改人ID（关联 sys_user.id）',
    created_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_config_key (config_key),
    KEY idx_group_key (group_key)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '系统配置表';

-- 二、日志、安全与运维
-- 10. 操作日志表
CREATE TABLE IF NOT EXISTS sys_operation_log
(
    id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志ID',
    user_id        BIGINT UNSIGNED          DEFAULT NULL COMMENT '操作人ID（关联 sys_user.id）',
    user_name      VARCHAR(50)              DEFAULT NULL COMMENT '操作人名称（列表「操作人」列）',
    log_type       TINYINT         NOT NULL DEFAULT 2 COMMENT '日志类型：1登录 2业务操作 3安全事件',
    module         VARCHAR(50)              DEFAULT NULL COMMENT '所属模块（如 壁纸管理），用于筛选统计',
    action         VARCHAR(50)              DEFAULT NULL COMMENT '动作（新增/修改/删除/导出/审核/封禁）',
    target         VARCHAR(200)             DEFAULT NULL COMMENT '操作对象（如 壁纸《云海日出》）',
    detail         TEXT COMMENT '操作详情（关键字段前后变化）',
    request_uri    VARCHAR(255)             DEFAULT NULL COMMENT '请求地址',
    request_method VARCHAR(10)              DEFAULT NULL COMMENT '请求方式：GET/POST/PUT/DELETE',
    params         TEXT COMMENT '请求参数（脱敏后 JSON）',
    ip             VARCHAR(64)              DEFAULT NULL COMMENT '操作 IP',
    ip_location    VARCHAR(100)             DEFAULT NULL COMMENT 'IP 归属地（列表「IP / 归属地」列）',
    user_agent     VARCHAR(500)             DEFAULT NULL COMMENT '浏览器 UA',
    duration       INT UNSIGNED             DEFAULT NULL COMMENT '请求耗时（毫秒）',
    status         TINYINT         NOT NULL DEFAULT 1 COMMENT '结果：1成功 0失败',
    created_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_module (module),
    KEY idx_log_type (log_type),
    KEY idx_created_at (created_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '操作日志表';

-- 11. 登录/事件日志表（后台登录日历）
CREATE TABLE IF NOT EXISTS sys_login_log
(
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志ID',
    user_id     BIGINT UNSIGNED          DEFAULT NULL COMMENT '用户ID（关联 sys_user.id）',
    user_name   VARCHAR(50)              DEFAULT NULL COMMENT '用户名称（日历事件与时间轴展示）',
    login_type  VARCHAR(20)     NOT NULL DEFAULT 'login' COMMENT '事件类型：login登录 logout退出 audit审核 setting修改',
    module      VARCHAR(50)              DEFAULT NULL COMMENT '所属模块（用户管理/评论管理/系统设置等，决定事件颜色）',
    action      VARCHAR(50)              DEFAULT NULL COMMENT '事件动作（登录/退出/审核通过/修改设置）',
    target      VARCHAR(200)             DEFAULT NULL COMMENT '事件对象（如 评论 #2001）',
    ip          VARCHAR(64)              DEFAULT NULL COMMENT 'IP 地址',
    location    VARCHAR(100)             DEFAULT NULL COMMENT 'IP 归属地',
    device      VARCHAR(100)             DEFAULT NULL COMMENT '设备信息',
    browser     VARCHAR(100)             DEFAULT NULL COMMENT '浏览器名称与版本',
    os          VARCHAR(50)              DEFAULT NULL COMMENT '操作系统',
    user_agent  VARCHAR(500)             DEFAULT NULL COMMENT '完整 UA',
    status      TINYINT         NOT NULL DEFAULT 1 COMMENT '结果：1成功 0失败',
    fail_reason VARCHAR(200)             DEFAULT NULL COMMENT '失败原因（密码错误/账号锁定等）',
    login_time  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '事件时间（日历按此字段归类日期）',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_login_time (login_time),
    KEY idx_login_type (login_type)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '登录/事件日志表（登录日历）';

-- 12. 安全日志表
CREATE TABLE IF NOT EXISTS sys_security_log
(
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志ID',
    action        VARCHAR(50)     NOT NULL COMMENT '操作类型（启用防护/关闭防护/新增封禁/解除封禁/更新策略）',
    target        VARCHAR(200)             DEFAULT NULL COMMENT '操作对象（防护项名称、封禁 IP/设备号）',
    detail        TEXT COMMENT '操作详情（列表「操作详情」列）',
    operator_id   BIGINT UNSIGNED          DEFAULT NULL COMMENT '操作人ID（关联 sys_user.id）',
    operator_name VARCHAR(50)              DEFAULT NULL COMMENT '操作人名称（列表「操作人」列）',
    ip            VARCHAR(64)              DEFAULT NULL COMMENT '操作人 IP',
    ip_location   VARCHAR(100)             DEFAULT NULL COMMENT 'IP 归属地',
    created_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
    PRIMARY KEY (id),
    KEY idx_operator_id (operator_id),
    KEY idx_created_at (created_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '安全日志表';

-- 13. 安全防护项表
CREATE TABLE IF NOT EXISTS sys_security_protection
(
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '防护项ID',
    key_name    VARCHAR(50)     NOT NULL COMMENT '防护项标识：login/xss/sql/rate/upload/admin',
    title       VARCHAR(50)     NOT NULL COMMENT '防护项名称（如：登录失败锁定）',
    description VARCHAR(255)             DEFAULT NULL COMMENT '防护说明（页面副标题）',
    enabled     TINYINT         NOT NULL DEFAULT 1 COMMENT '是否启用：1启用 0关闭',
    options     JSON                     DEFAULT NULL COMMENT '附加参数（JSON，如登录失败次数、锁定时长）',
    sort        INT             NOT NULL DEFAULT 0 COMMENT '排序值',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_key_name (key_name)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '安全防护项表';

-- 14. 封禁记录表
CREATE TABLE IF NOT EXISTS sys_ban_record
(
    id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '封禁记录ID',
    type           VARCHAR(20)     NOT NULL COMMENT '封禁类型：ip IP封禁 device设备封禁 user用户封禁',
    target         VARCHAR(100)    NOT NULL COMMENT '封禁对象（IP / 设备号 / 用户ID）',
    banned_user_id BIGINT UNSIGNED          DEFAULT NULL COMMENT '被封禁用户ID（type=user 时写入）',
    ban_scope      VARCHAR(20)     NOT NULL DEFAULT 'all' COMMENT '封禁范围：all全部 upload禁止上传 comment禁止评论 download禁止下载',
    reason         VARCHAR(255)    NOT NULL COMMENT '封禁原因（必填）',
    duration       VARCHAR(20)     NOT NULL DEFAULT 'permanent' COMMENT '封禁期限：permanent 1d 7d 30d',
    expires_at     DATETIME                 DEFAULT NULL COMMENT '解封时间（NULL 为永久封禁）',
    status         TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1封禁中 0已解除',
    operator_id    BIGINT UNSIGNED          DEFAULT NULL COMMENT '操作人ID（关联 sys_user.id）',
    operator_name  VARCHAR(50)              DEFAULT NULL COMMENT '操作人名称（列表「操作人」列）',
    unbanned_by    BIGINT UNSIGNED          DEFAULT NULL COMMENT '解封操作人ID',
    unbanned_at    DATETIME                 DEFAULT NULL COMMENT '解除封禁时间',
    remark         VARCHAR(255)             DEFAULT NULL COMMENT '备注',
    created_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '封禁时间',
    updated_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_type_target (type, target),
    KEY idx_banned_user_id (banned_user_id),
    KEY idx_status (status),
    KEY idx_expires_at (expires_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '封禁记录表';

-- 15. 回收站表
CREATE TABLE IF NOT EXISTS sys_recycle_bin
(
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '回收站记录ID',
    source_label  VARCHAR(50)              DEFAULT NULL COMMENT '来源名称（列表「原来源」列，如 壁纸列表）',
    source_path   VARCHAR(200)             DEFAULT NULL COMMENT '来源页面路由（还原后跳转使用）',
    target_type   VARCHAR(30)     NOT NULL COMMENT '对象类型（冗余，便于按类型筛选）',
    target_id     BIGINT UNSIGNED NOT NULL COMMENT '对象原主键（还原时去重判断）',
    title         VARCHAR(200)             DEFAULT NULL COMMENT '已删除内容标题（列表「已删除内容」列）',
    description   VARCHAR(500)             DEFAULT NULL COMMENT '内容摘要（列表副标题）',
    data          JSON                     DEFAULT NULL COMMENT '原始记录快照（JSON）',
    operator_id   BIGINT UNSIGNED          DEFAULT NULL COMMENT '删除操作人ID',
    operator_name VARCHAR(50)              DEFAULT NULL COMMENT '删除操作人名称',
    status        TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：0在回收站 1已还原 2已彻底删除',
    deleted_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '删除时间（列表「删除时间」列）',
    restored_at   DATETIME                 DEFAULT NULL COMMENT '还原时间',
    PRIMARY KEY (id),
    KEY idx_target (target_type, target_id),
    KEY idx_status (status),
    KEY idx_deleted_at (deleted_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '回收站表';

-- 16. 每日统计快照表
CREATE TABLE IF NOT EXISTS sys_stats_daily
(
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    stat_date       DATE            NOT NULL COMMENT '统计日期（唯一）',
    wallpaper_total INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '壁纸总数',
    wallpaper_new   INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '当日新增壁纸',
    user_total      INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '注册用户总数',
    user_new        INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '当日新增用户',
    visit_count     INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '当日访问量（卡片「今日访问」）',
    unique_visit    INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '当日独立访客数',
    download_count  INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '当日下载次数',
    like_count      INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '当日点赞次数',
    comment_count   INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '当日评论数',
    post_count      INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '当日社区发帖数',
    pending_audit   INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '待审核总数（卡片「待审核」）',
    feedback_count  INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '当日新增反馈/举报数',
    reward_amount   DECIMAL(10, 2)  NOT NULL DEFAULT 0.00 COMMENT '当日打赏总额（元）',
    activity_count  INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '当日进行中的活动数',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_stat_date (stat_date)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '每日统计快照表（数据大屏）';

-- 17. 访问记录表
CREATE TABLE IF NOT EXISTS sys_visit_log
(
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id    BIGINT UNSIGNED          DEFAULT NULL COMMENT '访客用户ID（NULL 为游客）',
    ip         VARCHAR(64)              DEFAULT NULL COMMENT '访问 IP',
    location   VARCHAR(100)             DEFAULT NULL COMMENT 'IP 归属地',
    device     VARCHAR(100)             DEFAULT NULL COMMENT '设备信息',
    browser    VARCHAR(100)             DEFAULT NULL COMMENT '浏览器',
    path       VARCHAR(255)             DEFAULT NULL COMMENT '访问路径',
    referer    VARCHAR(255)             DEFAULT NULL COMMENT '来源页面',
    user_agent VARCHAR(500)             DEFAULT NULL COMMENT '完整 UA',
    visited_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '访问时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_visited_at (visited_at),
    KEY idx_path (path)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '访问记录表（数据大屏统计）';

-- 三、公告与消息
-- 18. 公告表
CREATE TABLE IF NOT EXISTS sys_notice
(
    id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '公告ID',
    title          VARCHAR(200)    NOT NULL COMMENT '公告标题',
    type           VARCHAR(20)     NOT NULL DEFAULT '公告' COMMENT '类型：公告 活动 审核 维护',
    channel        VARCHAR(20)     NOT NULL DEFAULT 'all' COMMENT '展示位置：front首页公告 backend后台铃铛 community社区公告 all全部',
    summary        VARCHAR(500)             DEFAULT NULL COMMENT '摘要（列表副标题/弹窗简介）',
    content        LONGTEXT COMMENT '公告正文',
    cover_url      VARCHAR(500)             DEFAULT NULL COMMENT '封面图地址（可选）',
    status         TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：0草稿 1已发布 2已下架',
    pinned         TINYINT         NOT NULL DEFAULT 0 COMMENT '是否置顶：1置顶 0普通',
    popup          TINYINT         NOT NULL DEFAULT 0 COMMENT '是否弹窗展示：1是 0否',
    remind_days    INT             NOT NULL DEFAULT 7 COMMENT '「不再提示」屏蔽天数（0 表示不可屏蔽）',
    start_at       DATETIME                 DEFAULT NULL COMMENT '生效开始时间（NULL 立即生效）',
    end_at         DATETIME                 DEFAULT NULL COMMENT '失效时间（NULL 长期有效）',
    views          INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '浏览量',
    publisher_id   BIGINT UNSIGNED          DEFAULT NULL COMMENT '发布人ID（关联 sys_user.id）',
    publisher_name VARCHAR(50)              DEFAULT NULL COMMENT '发布人名称（冗余展示）',
    publish_time   DATETIME                 DEFAULT NULL COMMENT '发布时间',
    created_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at     DATETIME                 DEFAULT NULL COMMENT '删除时间（回收站）',
    PRIMARY KEY (id),
    KEY idx_channel_status (channel, status),
    KEY idx_start_end (start_at, end_at),
    KEY idx_created_at (created_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '公告表（公告管理/首页公告/社区公告）';

-- 19. 公告已读表
CREATE TABLE IF NOT EXISTS sys_notice_read
(
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    notice_id     BIGINT UNSIGNED NOT NULL COMMENT '公告ID（关联 sys_notice.id）',
    user_id       BIGINT UNSIGNED NOT NULL COMMENT '用户ID（关联 sys_user.id）',
    dismissed     TINYINT         NOT NULL DEFAULT 0 COMMENT '是否不再提示：1是 0否',
    dismiss_until DATETIME                 DEFAULT NULL COMMENT '不再提示截止时间（按 remind_days 计算）',
    read_at       DATETIME                 DEFAULT NULL COMMENT '已读时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_notice_user (notice_id, user_id),
    KEY idx_user_id (user_id)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '公告已读表';

-- 20. 站内消息表
CREATE TABLE IF NOT EXISTS sys_message
(
    id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '消息ID',
    type           TINYINT         NOT NULL DEFAULT 1 COMMENT '类型：1系统 2审核 3关注 4评论 5点赞 6活动 7打赏 8公告',
    title          VARCHAR(200)    NOT NULL COMMENT '消息标题',
    content        TEXT COMMENT '消息正文',
    biz_type       VARCHAR(30)              DEFAULT NULL COMMENT '业务类型：wallpaper/comment/post/submission/activity/reward/notice',
    biz_id         BIGINT UNSIGNED          DEFAULT NULL COMMENT '业务对象ID',
    link           VARCHAR(500)             DEFAULT NULL COMMENT '前端跳转地址',
    receiver_scope VARCHAR(20)     NOT NULL DEFAULT 'user' COMMENT '接收范围：user指定用户 role指定角色 all全员',
    receiver_ids   TEXT COMMENT '指定接收对象（JSON 数组，scope=user 存用户ID，scope=role 存角色ID）',
    status         TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：0草稿 1已发布 2已撤回',
    sender_id      BIGINT UNSIGNED          DEFAULT NULL COMMENT '发送人ID（NULL 为系统消息）',
    sender_name    VARCHAR(50)              DEFAULT NULL COMMENT '发送人名称（冗余展示）',
    publish_time   DATETIME                 DEFAULT NULL COMMENT '发送时间',
    created_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at     DATETIME                 DEFAULT NULL COMMENT '删除时间（回收站）',
    PRIMARY KEY (id),
    KEY idx_type (type),
    KEY idx_biz (biz_type, biz_id),
    KEY idx_publish_time (publish_time)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '站内消息表（消息中心）';

-- 21. 站内消息已读表
CREATE TABLE IF NOT EXISTS sys_message_read
(
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    message_id BIGINT UNSIGNED NOT NULL COMMENT '消息ID（关联 sys_message.id）',
    user_id    BIGINT UNSIGNED NOT NULL COMMENT '接收用户ID（关联 sys_user.id）',
    is_read    TINYINT         NOT NULL DEFAULT 0 COMMENT '是否已读：1已读 0未读',
    read_at    DATETIME                 DEFAULT NULL COMMENT '阅读时间',
    is_deleted TINYINT         NOT NULL DEFAULT 0 COMMENT '用户是否删除该消息：1是 0否',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '投递时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_message_user (message_id, user_id),
    KEY idx_user_unread (user_id, is_read),
    KEY idx_message_id (message_id)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '站内消息已读表';

-- 四、用户扩展
-- 22. 用户资料统计表
CREATE TABLE IF NOT EXISTS user_profile_stat
(
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id         BIGINT UNSIGNED NOT NULL COMMENT '用户ID（关联 sys_user.id，唯一）',
    posts           INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '发帖数',
    shares          INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '分享数',
    likes_received  INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '获赞数（作品+帖子被赞合计）',
    views_received  INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '获览数（作品+帖子被浏览合计）',
    following_count INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '关注数',
    follower_count  INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '粉丝数',
    favorite_count  INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '收藏数',
    upload_count    INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '上传壁纸数',
    download_count  INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '作品被下载次数',
    comment_count   INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '发表评论数',
    points_total    INT             NOT NULL DEFAULT 0 COMMENT '当前积分（冗余，权威值在 user_points_account）',
    level           TINYINT         NOT NULL DEFAULT 1 COMMENT '当前等级（冗余）',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_id (user_id)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '用户资料统计表';

-- 23. 用户名修改记录表
CREATE TABLE IF NOT EXISTS user_name_change_log
(
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id    BIGINT UNSIGNED NOT NULL COMMENT '用户ID（关联 sys_user.id）',
    old_name   VARCHAR(50)     NOT NULL COMMENT '修改前用户名',
    new_name   VARCHAR(50)     NOT NULL COMMENT '修改后用户名',
    ip         VARCHAR(64)              DEFAULT NULL COMMENT '操作 IP',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '修改时间（按月统计次数）',
    PRIMARY KEY (id),
    KEY idx_user_created (user_id, created_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '用户名修改记录表';

-- 24. 用户设备表
CREATE TABLE IF NOT EXISTS user_device
(
    id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id        BIGINT UNSIGNED NOT NULL COMMENT '用户ID（关联 sys_user.id）',
    device_id      VARCHAR(100)    NOT NULL COMMENT '设备唯一标识（前端指纹）',
    device_name    VARCHAR(100)             DEFAULT NULL COMMENT '设备名称（如 iPhone 15）',
    os             VARCHAR(50)              DEFAULT NULL COMMENT '操作系统',
    browser        VARCHAR(100)             DEFAULT NULL COMMENT '浏览器',
    ip             VARCHAR(64)              DEFAULT NULL COMMENT '最近使用 IP',
    location       VARCHAR(100)             DEFAULT NULL COMMENT 'IP 归属地',
    trusted        TINYINT         NOT NULL DEFAULT 0 COMMENT '是否信任设备：1是 0否',
    last_active_at DATETIME                 DEFAULT NULL COMMENT '最近活跃时间',
    created_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '首次登录时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_device (user_id, device_id),
    KEY idx_last_active_at (last_active_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '用户设备表';

-- 25. 用户关注表
CREATE TABLE IF NOT EXISTS user_follow
(
    id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    follower_id  BIGINT UNSIGNED NOT NULL COMMENT '关注者ID（关联 sys_user.id）',
    following_id BIGINT UNSIGNED NOT NULL COMMENT '被关注者ID（关联 sys_user.id）',
    status       TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1关注中 0已取消',
    created_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '关注时间',
    updated_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间（取消关注）',
    PRIMARY KEY (id),
    UNIQUE KEY uk_follow (follower_id, following_id),
    KEY idx_following_id (following_id),
    KEY idx_status (status)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '用户关注表';

-- 26. 审核员申请表
CREATE TABLE IF NOT EXISTS user_reviewer_apply
(
    id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '申请ID',
    user_id        BIGINT UNSIGNED NOT NULL COMMENT '申请用户ID（关联 sys_user.id）',
    contact        VARCHAR(100)             DEFAULT NULL COMMENT '联系方式（邮箱/微信/手机）',
    reason         TEXT COMMENT '申请理由',
    signature      VARCHAR(50)              DEFAULT NULL COMMENT '署名',
    level_at_apply TINYINT                  DEFAULT NULL COMMENT '申请时等级（门槛 Lv.10）',
    status         TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：0待审核 1已通过 2已驳回 3已取消',
    reviewer_id    BIGINT UNSIGNED          DEFAULT NULL COMMENT '审核人ID（关联 sys_user.id）',
    review_remark  VARCHAR(255)             DEFAULT NULL COMMENT '审核备注',
    reviewed_at    DATETIME                 DEFAULT NULL COMMENT '审核时间',
    created_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '申请时间',
    updated_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_status (status)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '审核员申请表';

-- 27. 等级配置表
CREATE TABLE IF NOT EXISTS user_level_config
(
    id                   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    level                TINYINT         NOT NULL COMMENT '等级（1-10，唯一）',
    title                VARCHAR(50)     NOT NULL COMMENT '等级称号（如：墨、墨痕…一笔无涯）',
    min_points           INT             NOT NULL DEFAULT 0 COMMENT '达到该等级所需积分门槛',
    daily_download_limit INT             NOT NULL DEFAULT 0 COMMENT '每日下载额度（0 表示不限）',
    badge_color          VARCHAR(20)              DEFAULT NULL COMMENT '等级专属配色（如 #d4af37）',
    icon                 VARCHAR(50)              DEFAULT NULL COMMENT '等级徽章图标标识',
    description          VARCHAR(255)             DEFAULT NULL COMMENT '等级说明',
    status               TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用 0停用',
    created_at           DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at           DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_level (level)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '等级配置表';

-- 28. 用户积分账户表
CREATE TABLE IF NOT EXISTS user_points_account
(
    id                     BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id                BIGINT UNSIGNED NOT NULL COMMENT '用户ID（关联 sys_user.id，唯一）',
    points                 INT             NOT NULL DEFAULT 50 COMMENT '当前积分（最低 50）',
    level                  TINYINT         NOT NULL DEFAULT 1 COMMENT '当前等级（按 user_level_config 计算）',
    daily_gained           INT             NOT NULL DEFAULT 0 COMMENT '今日已获得积分',
    gained_date            DATE                     DEFAULT NULL COMMENT '今日积分所属日期（跨天重置）',
    daily_limit            INT             NOT NULL DEFAULT 12 COMMENT '每日积分上限（默认 12）',
    total_gained           INT             NOT NULL DEFAULT 0 COMMENT '累计获得积分',
    total_deducted         INT             NOT NULL DEFAULT 0 COMMENT '累计扣除积分',
    register_bonus_granted TINYINT         NOT NULL DEFAULT 0 COMMENT '注册奖励是否已发放：1是 0否',
    last_visit_date        DATE                     DEFAULT NULL COMMENT '最近访问日期（每日登录加分判断）',
    frozen_until           DATETIME                 DEFAULT NULL COMMENT '积分冻结截止时间（NULL 为正常）',
    freeze_reason          VARCHAR(255)             DEFAULT NULL COMMENT '最近冻结原因',
    version                INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '乐观锁版本号',
    created_at             DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at             DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_id (user_id),
    KEY idx_level (level)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '用户积分账户表';

-- 29. 积分流水表
CREATE TABLE IF NOT EXISTS user_points_record
(
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '流水ID',
    user_id       BIGINT UNSIGNED NOT NULL COMMENT '用户ID（关联 sys_user.id）',
    amount        INT             NOT NULL COMMENT '变动值（正数加分，负数扣分）',
    balance_after INT             NOT NULL COMMENT '变动后积分',
    method        VARCHAR(50)              DEFAULT NULL COMMENT '变动方式文案（每日登录/壁纸点赞·发布者/参与活动…）',
    biz_type      VARCHAR(30)              DEFAULT NULL COMMENT '业务类型：login/register/activity/like/comment/download/upload/admin/violation',
    biz_id        VARCHAR(100)             DEFAULT NULL COMMENT '业务对象ID或幂等键（防重复发放）',
    remark        VARCHAR(255)             DEFAULT NULL COMMENT '备注',
    created_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发生时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_biz (user_id, biz_type, biz_id),
    KEY idx_user_created (user_id, created_at),
    KEY idx_created_at (created_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '积分流水表';

-- 30. 积分违规记录表
CREATE TABLE IF NOT EXISTS user_points_violation
(
    id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '记录ID',
    user_id      BIGINT UNSIGNED NOT NULL COMMENT '用户ID（关联 sys_user.id）',
    reason       VARCHAR(255)    NOT NULL COMMENT '违规原因（如：短时间内高频获取积分，疑似脚本刷分）',
    detect_type  VARCHAR(20)              DEFAULT NULL COMMENT '检测类型：auto_burst高频加分 auto_daily单日超限 auto_jump异常跳变 manual人工判定',
    freeze_days  INT             NOT NULL DEFAULT 7 COMMENT '冻结天数（默认 7）',
    frozen_from  DATETIME                 DEFAULT NULL COMMENT '冻结开始时间',
    frozen_until DATETIME                 DEFAULT NULL COMMENT '冻结结束时间',
    status       TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：0生效中 1已解除 2已到期',
    operator_id  BIGINT UNSIGNED          DEFAULT NULL COMMENT '处理人ID（人工判定时写入）',
    created_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '检测时间',
    updated_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_user_status (user_id, status),
    KEY idx_created_at (created_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '积分违规记录表';

-- 31. 每日下载额度表
CREATE TABLE IF NOT EXISTS user_download_quota
(
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id     BIGINT UNSIGNED NOT NULL COMMENT '用户ID（关联 sys_user.id）',
    stat_date   DATE            NOT NULL COMMENT '额度所属日期',
    used_count  INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '当日已用下载次数',
    limit_count INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '当日下载额度（0 表示不限）',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_date (user_id, stat_date)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '每日下载额度表';

-- 五、壁纸内容
-- 32. 壁纸表
CREATE TABLE IF NOT EXISTS wallpaper
(
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '壁纸ID',
    title         VARCHAR(200)    NOT NULL COMMENT '壁纸标题（列表「标题」列）',
    description   TEXT COMMENT '壁纸简介/描述',
    category_id   BIGINT UNSIGNED          DEFAULT NULL COMMENT '分类ID（关联 wallpaper_category.id）',
    category_name VARCHAR(50)              DEFAULT NULL COMMENT '分类名称（冗余展示）',
    author_id     BIGINT UNSIGNED          DEFAULT NULL COMMENT '上传者ID（关联 sys_user.id）',
    author_name   VARCHAR(50)              DEFAULT NULL COMMENT '作者署名（冗余展示）',
    cover_url     VARCHAR(500)             DEFAULT NULL COMMENT '封面地址（动态壁纸取首帧）',
    thumb_url     VARCHAR(500)             DEFAULT NULL COMMENT '缩略图地址（列表小图，减小带宽）',
    file_url      VARCHAR(500)             DEFAULT NULL COMMENT '源文件地址（图片或视频）',
    file_type     VARCHAR(20)     NOT NULL DEFAULT 'image' COMMENT '文件类型：image静态图片 video动态壁纸',
    mime_type     VARCHAR(100)             DEFAULT NULL COMMENT '文件 MIME 类型',
    orientation   VARCHAR(20)     NOT NULL DEFAULT 'landscape' COMMENT '方向频道：landscape横屏 portrait竖屏 avatar头像',
    resolution    VARCHAR(20)              DEFAULT NULL COMMENT '分辨率档位文本（1080P/2K/4K）',
    width         INT UNSIGNED             DEFAULT NULL COMMENT '实际宽度（像素）',
    height        INT UNSIGNED             DEFAULT NULL COMMENT '实际高度（像素）',
    file_size     BIGINT UNSIGNED          DEFAULT NULL COMMENT '文件大小（字节，配合上传限制校验）',
    duration      INT UNSIGNED             DEFAULT NULL COMMENT '视频时长（秒，仅动态壁纸）',
    files         JSON                     DEFAULT NULL COMMENT '多尺寸/多格式文件明细（JSON 数组：url/thumb/type/width/height/size/duration）',
    gradient      VARCHAR(255)             DEFAULT NULL COMMENT '占位渐变（加载前的预览底色）',
    series_key    VARCHAR(50)              DEFAULT NULL COMMENT '同系列标识（详情页「同系列」推荐用）',
    is_official   TINYINT         NOT NULL DEFAULT 0 COMMENT '是否官方作品：1是 0否',
    is_animated   TINYINT         NOT NULL DEFAULT 0 COMMENT '是否动态壁纸：1是 0否',
    copyright     VARCHAR(100)             DEFAULT NULL COMMENT '版权/授权说明（原创/已授权/转载）',
    source_url    VARCHAR(500)             DEFAULT NULL COMMENT '来源链接（转载时填写）',
    views         INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '浏览量（列表「浏览」列）',
    likes         INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '点赞数（列表「点赞」列）',
    favorites     INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '收藏数',
    comments      INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '评论数',
    shares        INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '分享数',
    downloads     INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '下载次数',
    status        TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：0待审核 1已发布 2未通过 3已下架',
    audit_remark  VARCHAR(500)             DEFAULT NULL COMMENT '审核备注（未通过时展示给上传者）',
    audit_by      BIGINT UNSIGNED          DEFAULT NULL COMMENT '审核人ID（关联 sys_user.id）',
    audit_at      DATETIME                 DEFAULT NULL COMMENT '审核时间',
    published_at  DATETIME                 DEFAULT NULL COMMENT '发布成功时间',
    sort          INT             NOT NULL DEFAULT 0 COMMENT '排序权重（越大越靠前）',
    created_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间（列表「日期」列）',
    updated_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at    DATETIME                 DEFAULT NULL COMMENT '删除时间（回收站）',
    PRIMARY KEY (id),
    KEY idx_category_id (category_id),
    KEY idx_author_id (author_id),
    KEY idx_status_created (status, created_at),
    KEY idx_orientation (orientation),
    KEY idx_series_key (series_key),
    KEY idx_sort (sort),
    KEY idx_downloads (downloads)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '壁纸表';

-- 33. 分类表
CREATE TABLE IF NOT EXISTS wallpaper_category
(
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '分类ID',
    parent_id       BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '上级分类ID，0为顶级',
    name            VARCHAR(50)     NOT NULL COMMENT '分类名称（唯一）',
    slug            VARCHAR(50)              DEFAULT NULL COMMENT '英文标识（前台路由/接口参数）',
    description     VARCHAR(255)             DEFAULT NULL COMMENT '分类描述（列表「描述」列）',
    cover_url       VARCHAR(500)             DEFAULT NULL COMMENT '分类封面图',
    icon            VARCHAR(50)              DEFAULT NULL COMMENT '分类图标标识',
    wallpaper_count INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '壁纸数量（统计缓存，列表「壁纸数」列）',
    post_count      INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '社区帖子数量（统计缓存）',
    sort            INT             NOT NULL DEFAULT 0 COMMENT '排序值',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用 0停用',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_name (name),
    UNIQUE KEY uk_slug (slug),
    KEY idx_parent_id (parent_id),
    KEY idx_sort (sort)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '分类表（壁纸/社区共用）';

-- 34. 标签表
CREATE TABLE IF NOT EXISTS wallpaper_tag
(
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '标签ID',
    name        VARCHAR(50)     NOT NULL COMMENT '标签名称（唯一）',
    slug        VARCHAR(50)              DEFAULT NULL COMMENT '英文标识（标签页路由）',
    color       VARCHAR(20)              DEFAULT NULL COMMENT '标签配色（前台标签底色）',
    description VARCHAR(255)             DEFAULT NULL COMMENT '标签说明',
    use_count   INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '被壁纸引用次数（标签管理页统计）',
    sort        INT             NOT NULL DEFAULT 0 COMMENT '排序值',
    status      TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用 0停用',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_name (name),
    UNIQUE KEY uk_slug (slug),
    KEY idx_status (status)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '标签表';

-- 35. 壁纸-标签表
CREATE TABLE IF NOT EXISTS wallpaper_tag_rel
(
    id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    wallpaper_id BIGINT UNSIGNED NOT NULL COMMENT '壁纸ID（关联 wallpaper.id）',
    tag_id       BIGINT UNSIGNED NOT NULL COMMENT '标签ID（关联 wallpaper_tag.id）',
    created_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '绑定时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_wallpaper_tag (wallpaper_id, tag_id),
    KEY idx_tag_id (tag_id)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '壁纸-标签表';

-- 六、社区内容
-- 36. 帖子表
CREATE TABLE IF NOT EXISTS community_post
(
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '帖子ID',
    user_id       BIGINT UNSIGNED NOT NULL COMMENT '发布用户ID（关联 sys_user.id）',
    user_name     VARCHAR(50)              DEFAULT NULL COMMENT '发布人名称（冗余展示）',
    title         VARCHAR(200)    NOT NULL COMMENT '帖子标题',
    excerpt       VARCHAR(500)             DEFAULT NULL COMMENT '摘要（列表「内容」列）',
    category_id   BIGINT UNSIGNED          DEFAULT NULL COMMENT '分类ID（关联 wallpaper_category.id）',
    category_name VARCHAR(50)              DEFAULT NULL COMMENT '分类名称（冗余展示）',
    content       LONGTEXT COMMENT '正文内容',
    images        JSON                     DEFAULT NULL COMMENT '配图地址数组（九宫格预览与「+N」弹窗）',
    cover_url     VARCHAR(500)             DEFAULT NULL COMMENT '封面图（列表缩略图）',
    tags          JSON                     DEFAULT NULL COMMENT '标签数组（如 ["风景","冷色调","4K"]）',
    wallpaper_id  BIGINT UNSIGNED          DEFAULT NULL COMMENT '关联壁纸ID（分享壁纸时写入）',
    visibility    VARCHAR(20)     NOT NULL DEFAULT 'public' COMMENT '可见性：public公开 private仅自己 whitelist指定可见 blacklist指定不可见',
    views         INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '浏览量',
    likes         INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '点赞数',
    favorites     INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '收藏数',
    comments      INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '评论数',
    shares        INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '分享数',
    status        TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：0待审核 1正常 2已隐藏 3未通过',
    audit_remark  VARCHAR(500)             DEFAULT NULL COMMENT '审核备注',
    audit_by      BIGINT UNSIGNED          DEFAULT NULL COMMENT '审核人ID',
    audit_at      DATETIME                 DEFAULT NULL COMMENT '审核时间',
    is_top        TINYINT         NOT NULL DEFAULT 0 COMMENT '是否置顶：1是 0否',
    is_featured   TINYINT         NOT NULL DEFAULT 0 COMMENT '是否推荐：1是 0否',
    published_at  DATETIME                 DEFAULT NULL COMMENT '发布时间（草稿发布后写入）',
    created_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间（列表「时间」列）',
    updated_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at    DATETIME                 DEFAULT NULL COMMENT '删除时间（回收站）',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_category_id (category_id),
    KEY idx_status_created (status, created_at),
    KEY idx_visibility (visibility),
    KEY idx_wallpaper_id (wallpaper_id)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '帖子表（社区内容）';

-- 37. 帖子可见性用户表
CREATE TABLE IF NOT EXISTS community_post_visibility_user
(
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    post_id    BIGINT UNSIGNED NOT NULL COMMENT '帖子ID（关联 community_post.id）',
    user_id    BIGINT UNSIGNED NOT NULL COMMENT '目标用户ID（关联 sys_user.id）',
    type       VARCHAR(10)     NOT NULL DEFAULT 'allow' COMMENT '类型：allow白名单可见 block黑名单不可见',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_post_user (post_id, user_id),
    KEY idx_user_id (user_id)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '帖子可见性用户表（白/黑名单）';

-- 七、互动内容
-- 38. 用户点赞表
CREATE TABLE IF NOT EXISTS user_like
(
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id         BIGINT UNSIGNED NOT NULL COMMENT '点赞用户ID（关联 sys_user.id）',
    target_type     VARCHAR(20)     NOT NULL COMMENT '点赞对象类型：wallpaper 壁纸 / post 帖子 / comment 评论',
    target_id       BIGINT UNSIGNED NOT NULL COMMENT '点赞对象ID（按 target_type 关联 wallpaper.id、community_post.id 或 user_comment.id）',
    target_owner_id BIGINT UNSIGNED          DEFAULT NULL COMMENT '被赞内容作者ID（用于发消息通知与累计获赞数）',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '点赞时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_target (user_id, target_type, target_id),
    KEY idx_target (target_type, target_id),
    KEY idx_target_owner (target_owner_id),
    KEY idx_created_at (created_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '用户点赞表（壁纸/帖子/评论多态）';

-- 39. 用户评论表
CREATE TABLE IF NOT EXISTS user_comment
(
    id               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '评论ID',
    user_id          BIGINT UNSIGNED NOT NULL COMMENT '评论用户ID（关联 sys_user.id）',
    user_name        VARCHAR(50)              DEFAULT NULL COMMENT '评论人名称（冗余展示）',
    target_type      VARCHAR(20)     NOT NULL COMMENT '评论对象类型：wallpaper 壁纸 / post 帖子',
    target_id        BIGINT UNSIGNED NOT NULL COMMENT '评论对象ID（按 target_type 关联 wallpaper.id 或 community_post.id）',
    target_owner_id  BIGINT UNSIGNED          DEFAULT NULL COMMENT '被评论内容作者ID（用于通知与评论数归属）',
    parent_id        BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '直接父评论ID，0为顶级',
    root_id          BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '顶级评论ID（楼层根，0为顶级）',
    reply_to_user_id BIGINT UNSIGNED          DEFAULT NULL COMMENT '被回复用户ID（回复某人时展示@）',
    reply_to_name    VARCHAR(50)              DEFAULT NULL COMMENT '被回复用户名称（冗余展示）',
    content          TEXT COMMENT '评论内容',
    images           JSON                     DEFAULT NULL COMMENT '评论配图地址数组（JSON）',
    likes            INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '点赞数（冗余，明细见 user_like）',
    status           TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：0待审核 1正常 2已隐藏 3未通过',
    audit_remark     VARCHAR(500)             DEFAULT NULL COMMENT '审核备注/驳回原因',
    audit_by         BIGINT UNSIGNED          DEFAULT NULL COMMENT '审核人ID',
    audit_at         DATETIME                 DEFAULT NULL COMMENT '审核时间',
    ip               VARCHAR(64)              DEFAULT NULL COMMENT '评论 IP',
    location         VARCHAR(100)             DEFAULT NULL COMMENT 'IP 归属地',
    created_at       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '评论时间',
    updated_at       DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at       DATETIME                 DEFAULT NULL COMMENT '删除时间（回收站）',
    PRIMARY KEY (id),
    KEY idx_target (target_type, target_id, status),
    KEY idx_parent_id (parent_id),
    KEY idx_root_id (root_id),
    KEY idx_user_id (user_id),
    KEY idx_created_at (created_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '用户评论表（壁纸/帖子多态）';

-- 40. 用户收藏表
CREATE TABLE IF NOT EXISTS user_favorite
(
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id         BIGINT UNSIGNED NOT NULL COMMENT '收藏用户ID（关联 sys_user.id）',
    target_type     VARCHAR(20)     NOT NULL COMMENT '收藏对象类型：wallpaper 壁纸 / post 帖子',
    target_id       BIGINT UNSIGNED NOT NULL COMMENT '收藏对象ID（按 target_type 关联 wallpaper.id 或 community_post.id）',
    target_owner_id BIGINT UNSIGNED          DEFAULT NULL COMMENT '被收藏内容作者ID（用于统计与通知）',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间（「收藏于」时间）',
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_target (user_id, target_type, target_id),
    KEY idx_target (target_type, target_id),
    KEY idx_user_created (user_id, created_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '用户收藏表（壁纸/帖子多态）';

-- 41. 用户壁纸下载记录表
CREATE TABLE IF NOT EXISTS user_download_log
(
    id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id      BIGINT UNSIGNED          DEFAULT NULL COMMENT '下载用户ID（NULL 为游客）',
    wallpaper_id BIGINT UNSIGNED NOT NULL COMMENT '壁纸ID（关联 wallpaper.id）',
    resolution   VARCHAR(20)              DEFAULT NULL COMMENT '下载分辨率档位',
    file_url     VARCHAR(500)             DEFAULT NULL COMMENT '实际下载文件地址',
    ip           VARCHAR(64)              DEFAULT NULL COMMENT '下载 IP',
    location     VARCHAR(100)             DEFAULT NULL COMMENT 'IP 归属地',
    device       VARCHAR(100)             DEFAULT NULL COMMENT '设备信息',
    source       VARCHAR(20)              DEFAULT NULL COMMENT '来源：list列表 detail详情 app客户端',
    created_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '下载时间',
    PRIMARY KEY (id),
    KEY idx_user_created (user_id, created_at),
    KEY idx_wallpaper_id (wallpaper_id),
    KEY idx_created_at (created_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '用户壁纸下载记录表';

-- 八、投稿与活动
-- 42. 投稿壁纸资源表
CREATE TABLE IF NOT EXISTS submission_wallpaper_asset
(
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '投稿ID',
    submit_no     VARCHAR(32)     NOT NULL COMMENT '投稿单号（唯一，前台展示与查询）',
    user_id       BIGINT UNSIGNED NOT NULL COMMENT '投稿用户ID（关联 sys_user.id）',
    user_name     VARCHAR(50)              DEFAULT NULL COMMENT '投稿人名称（审核列表冗余展示）',
    author        JSON                     DEFAULT NULL COMMENT '作者快照（JSON：name/avatar/avatarBg/avatarImage）',
    title         VARCHAR(200)    NOT NULL COMMENT '投稿标题',
    description   TEXT COMMENT '作品描述',
    category_id   BIGINT UNSIGNED          DEFAULT NULL COMMENT '分类ID（关联 wallpaper_category.id）',
    category_name VARCHAR(50)              DEFAULT NULL COMMENT '分类名称（冗余展示）',
    tags          VARCHAR(255)             DEFAULT NULL COMMENT '标签（逗号分隔）',
    target        VARCHAR(20)     NOT NULL DEFAULT 'wallpaper' COMMENT '投稿去向：wallpaper默认壁纸 community社区',
    activity_id   BIGINT UNSIGNED          DEFAULT NULL COMMENT '关联活动ID（活动投稿时写入，关联 activity.id）',
    file_type     VARCHAR(20)     NOT NULL DEFAULT 'image' COMMENT '文件类型：image图片 video动态壁纸',
    file_count    INT UNSIGNED    NOT NULL DEFAULT 1 COMMENT '文件数量',
    file_name     VARCHAR(255)             DEFAULT NULL COMMENT '主文件名（无封面时列表展示）',
    file_url      VARCHAR(500)             DEFAULT NULL COMMENT '主文件地址',
    mime_type     VARCHAR(100)             DEFAULT NULL COMMENT '主文件 MIME 类型',
    file_size     BIGINT UNSIGNED          DEFAULT NULL COMMENT '主文件大小（字节）',
    width         INT UNSIGNED             DEFAULT NULL COMMENT '宽度（像素）',
    height        INT UNSIGNED             DEFAULT NULL COMMENT '高度（像素）',
    duration      INT UNSIGNED             DEFAULT NULL COMMENT '视频时长（秒）',
    resolution    VARCHAR(20)              DEFAULT NULL COMMENT '分辨率档位（1080P/2K/4K）',
    orientation   VARCHAR(20)              DEFAULT 'landscape' COMMENT '方向：landscape横屏 portrait竖屏 avatar头像',
    files         JSON                     DEFAULT NULL COMMENT '多文件明细（JSON 数组：name/type/mime/url/thumb/size/width/height/duration/sort）',
    cover_url     VARCHAR(500)             DEFAULT NULL COMMENT '封面地址（首图/首帧）',
    thumb_url     VARCHAR(500)             DEFAULT NULL COMMENT '缩略图地址（列表预览）',
    status        TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：0待审核 1已通过 2已驳回 3已撤回',
    audit_remark  VARCHAR(500)             DEFAULT NULL COMMENT '审核备注/驳回原因',
    audit_by      BIGINT UNSIGNED          DEFAULT NULL COMMENT '审核人ID（关联 sys_user.id）',
    audit_at      DATETIME                 DEFAULT NULL COMMENT '审核时间',
    wallpaper_id  BIGINT UNSIGNED          DEFAULT NULL COMMENT '通过后生成的壁纸ID（关联 wallpaper.id）',
    post_id       BIGINT UNSIGNED          DEFAULT NULL COMMENT '通过后生成的帖子ID（关联 community_post.id）',
    ip            VARCHAR(64)              DEFAULT NULL COMMENT '提交 IP',
    created_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '投稿时间',
    updated_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at    DATETIME                 DEFAULT NULL COMMENT '删除时间（回收站）',
    PRIMARY KEY (id),
    UNIQUE KEY uk_submit_no (submit_no),
    KEY idx_user_id (user_id),
    KEY idx_status_created (status, created_at),
    KEY idx_activity_id (activity_id),
    KEY idx_category_id (category_id)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '投稿壁纸资源表';

-- 43. 活动表
CREATE TABLE IF NOT EXISTS activity
(
    id                BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '活动ID',
    activity_no       VARCHAR(32)     NOT NULL COMMENT '活动编号（对外展示，唯一）',
    title             VARCHAR(200)    NOT NULL COMMENT '活动标题',
    cover_url         VARCHAR(500)             DEFAULT NULL COMMENT '活动封面图',
    status            TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：0草稿 1即将开始 2进行中 3已结束 4已下架',
    category          VARCHAR(50)              DEFAULT NULL COMMENT '活动分类（壁纸征集/创作赛/打卡计划等）',
    summary           VARCHAR(500)             DEFAULT NULL COMMENT '活动简介',
    content           LONGTEXT COMMENT '活动详情正文',
    rules             JSON                     DEFAULT NULL COMMENT '参与规则数组（JSON）',
    benefits          JSON                     DEFAULT NULL COMMENT '参与福利数组（JSON，如「赠送积分 20」「专属徽章」）',
    tags              JSON                     DEFAULT NULL COMMENT '活动标签数组（JSON）',
    reward_points     INT             NOT NULL DEFAULT 0 COMMENT '参与奖励积分',
    target_count      INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '目标参与人数（进度条）',
    participant_count INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '已参与人数（统计缓存）',
    start_at          DATETIME                 DEFAULT NULL COMMENT '活动开始时间',
    end_at            DATETIME                 DEFAULT NULL COMMENT '活动结束时间',
    notice_start_at   DATETIME                 DEFAULT NULL COMMENT '预告/报名开始时间',
    notice_end_at     DATETIME                 DEFAULT NULL COMMENT '预告/报名截止时间',
    festival          VARCHAR(50)              DEFAULT NULL COMMENT '关联节日（圣诞节/元旦/春节等）',
    special_period    VARCHAR(50)              DEFAULT NULL COMMENT '特殊时段说明（如 元旦）',
    special_functions JSON                     DEFAULT NULL COMMENT '特殊功能开关（JSON，如活动期间关闭评论）',
    remark            VARCHAR(255)             DEFAULT NULL COMMENT '备注（卡片底部提示）',
    is_new            TINYINT         NOT NULL DEFAULT 0 COMMENT '是否新活动标记：1是 0否',
    sort              INT             NOT NULL DEFAULT 0 COMMENT '排序值',
    publisher_id      BIGINT UNSIGNED          DEFAULT NULL COMMENT '创建人ID（关联 sys_user.id）',
    created_at        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at        DATETIME                 DEFAULT NULL COMMENT '删除时间（回收站）',
    PRIMARY KEY (id),
    UNIQUE KEY uk_activity_no (activity_no),
    KEY idx_status_time (status, start_at, end_at),
    KEY idx_sort (sort)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '活动表';

-- 44. 活动报名表
CREATE TABLE IF NOT EXISTS activity_signup
(
    id                BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '报名ID',
    activity_id       BIGINT UNSIGNED NOT NULL COMMENT '活动ID（关联 activity.id）',
    user_id           BIGINT UNSIGNED NOT NULL COMMENT '用户ID（关联 sys_user.id）',
    user_name         VARCHAR(50)              DEFAULT NULL COMMENT '用户名称（冗余展示）',
    status            TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1已报名 0已取消',
    reward_points     INT             NOT NULL DEFAULT 0 COMMENT '本次报名对应奖励积分',
    reward_granted    TINYINT         NOT NULL DEFAULT 0 COMMENT '奖励是否已发放：1是 0否',
    reward_granted_at DATETIME                 DEFAULT NULL COMMENT '奖励发放时间',
    works_count       INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '提交作品数量',
    joined_at         DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '报名时间',
    cancelled_at      DATETIME                 DEFAULT NULL COMMENT '取消报名时间',
    created_at        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_activity_user (activity_id, user_id),
    KEY idx_user_id (user_id),
    KEY idx_status (status)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '活动报名表';

-- 九、邮件、举报、审核与打赏
-- 45. 邮件话术模板表
CREATE TABLE IF NOT EXISTS mail_template
(
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '模板ID',
    name       VARCHAR(100)    NOT NULL COMMENT '话术名称（如：壁纸审核驳回）',
    scene      VARCHAR(30)     NOT NULL DEFAULT '审核通知' COMMENT '场景：审核通知 违规处理 账号安全 运营通知',
    subject    VARCHAR(200)    NOT NULL COMMENT '邮件主题模板',
    content    LONGTEXT COMMENT '邮件正文模板（支持变量替换）',
    variables  JSON                     DEFAULT NULL COMMENT '可用变量数组（JSON）',
    builtin    TINYINT         NOT NULL DEFAULT 0 COMMENT '是否内置：1内置不可删除 0自定义',
    status     TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用 0停用',
    created_by BIGINT UNSIGNED          DEFAULT NULL COMMENT '创建人ID（关联 sys_user.id）',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_scene (scene),
    KEY idx_status (status)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '邮件话术模板表';

-- 46. 邮件发送记录表
CREATE TABLE IF NOT EXISTS mail_record
(
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '记录ID',
    batch_no        VARCHAR(32)     NOT NULL COMMENT '发送批次号（唯一）',
    template_id     BIGINT UNSIGNED          DEFAULT NULL COMMENT '使用话术ID（关联 mail_template.id）',
    template_name   VARCHAR(100)             DEFAULT NULL COMMENT '话术名称（列表「话术」列）',
    scene           VARCHAR(30)              DEFAULT NULL COMMENT '场景：审核通知/违规处理/账号安全/运营通知',
    subject         VARCHAR(200)             DEFAULT NULL COMMENT '实际发送主题（变量已替换）',
    content         LONGTEXT COMMENT '实际发送正文（变量已替换）',
    recipient_count INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '收件人总数',
    success_count   INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '成功数',
    fail_count      INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '失败数',
    status          TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：0发送中 1全部成功 2部分失败 3全部失败',
    fail_reason     VARCHAR(500)             DEFAULT NULL COMMENT '失败原因（整体失败时展示）',
    operator_id     BIGINT UNSIGNED          DEFAULT NULL COMMENT '操作人ID（关联 sys_user.id）',
    operator_name   VARCHAR(50)              DEFAULT NULL COMMENT '操作人名称',
    sent_at         DATETIME                 DEFAULT NULL COMMENT '发送完成时间（列表「发送时间」列）',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_batch_no (batch_no),
    KEY idx_status (status),
    KEY idx_sent_at (sent_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '邮件发送记录表';

-- 47. 邮件收件人明细表
CREATE TABLE IF NOT EXISTS mail_record_recipient
(
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    record_id   BIGINT UNSIGNED NOT NULL COMMENT '发送记录ID（关联 mail_record.id）',
    user_id     BIGINT UNSIGNED          DEFAULT NULL COMMENT '收件用户ID（关联 sys_user.id）',
    email       VARCHAR(120)    NOT NULL COMMENT '收件邮箱',
    status      TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：1成功 0失败',
    fail_reason VARCHAR(500)             DEFAULT NULL COMMENT '失败原因',
    sent_at     DATETIME                 DEFAULT NULL COMMENT '发送时间',
    PRIMARY KEY (id),
    KEY idx_record_id (record_id),
    KEY idx_status (status)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '邮件收件人明细表';

-- 48. 反馈/举报表
CREATE TABLE IF NOT EXISTS feedback
(
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '反馈ID（列表「编号」列）',
    reporter_id     BIGINT UNSIGNED          DEFAULT NULL COMMENT '反馈人ID（关联 sys_user.id）',
    reporter_name   VARCHAR(50)              DEFAULT NULL COMMENT '反馈人名称（列表「反馈人」列）',
    type            VARCHAR(20)     NOT NULL DEFAULT '其他' COMMENT '类型：壁纸 评论 帖子 用户 其他',
    target_type     VARCHAR(20)              DEFAULT NULL COMMENT '对象类型：wallpaper壁纸 comment评论 post帖子 user用户',
    target_id       BIGINT UNSIGNED          DEFAULT NULL COMMENT '对象ID（按 target_type 关联对应表；评论统一指向 user_comment.id）',
    target_name     VARCHAR(255)             DEFAULT NULL COMMENT '对象名称/描述（列表「举报对象」列）',
    target_owner_id BIGINT UNSIGNED          DEFAULT NULL COMMENT '被举报内容作者ID（便于批量处理与通知）',
    reason          TEXT COMMENT '举报理由/问题描述（列表「举报理由」列）',
    images          JSON                     DEFAULT NULL COMMENT '证据截图地址数组（JSON）',
    ip              VARCHAR(64)              DEFAULT NULL COMMENT '提交 IP',
    status          TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：0待处理 1处理中 2已处理',
    handle_action   VARCHAR(20)              DEFAULT NULL COMMENT '处理动作：ignore忽略 hide隐藏 offline下架 ban封禁 warn警告 delete删除',
    handler_id      BIGINT UNSIGNED          DEFAULT NULL COMMENT '处理人ID（关联 sys_user.id）',
    handler_name    VARCHAR(50)              DEFAULT NULL COMMENT '处理人名称（冗余展示）',
    handle_remark   VARCHAR(500)             DEFAULT NULL COMMENT '处理结果说明',
    handled_at      DATETIME                 DEFAULT NULL COMMENT '处理完成时间',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '反馈时间（列表「举报时间」列）',
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted_at      DATETIME                 DEFAULT NULL COMMENT '删除时间（回收站）',
    PRIMARY KEY (id),
    KEY idx_status_created (status, created_at),
    KEY idx_target (target_type, target_id),
    KEY idx_reporter_id (reporter_id)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '反馈/举报表（反馈处理）';

-- 49. 敏感词表
CREATE TABLE IF NOT EXISTS sensitive_word
(
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    word       VARCHAR(100)    NOT NULL COMMENT '敏感词（唯一）',
    category   VARCHAR(20)     NOT NULL DEFAULT '自定义' COMMENT '分类：政治 色情 暴恐 广告 辱骂 自定义',
    level      TINYINT         NOT NULL DEFAULT 1 COMMENT '等级：1提示 2拦截',
    action     VARCHAR(20)     NOT NULL DEFAULT 'review' COMMENT '处理方式：replace替换 block拦截 review转审核',
    replace_to VARCHAR(100)             DEFAULT '*' COMMENT '替换文本（action=replace 时使用）',
    source     VARCHAR(20)     NOT NULL DEFAULT 'manual' COMMENT '来源：manual手动 import导入 auto自动识别',
    status     TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用 0停用',
    created_by BIGINT UNSIGNED          DEFAULT NULL COMMENT '创建人ID',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_word (word),
    KEY idx_category (category),
    KEY idx_status (status)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '敏感词表';

-- 50. 审核记录表
CREATE TABLE IF NOT EXISTS audit_record
(
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '审核记录ID',
    target_type   VARCHAR(20)     NOT NULL COMMENT '对象类型：wallpaper壁纸 comment评论 post帖子 submission投稿 report举报 user用户',
    target_id     BIGINT UNSIGNED NOT NULL COMMENT '对象ID（按 target_type 关联对应表；评论统一指向 user_comment.id）',
    target_title  VARCHAR(200)             DEFAULT NULL COMMENT '对象标题（冗余展示）',
    action        VARCHAR(20)     NOT NULL COMMENT '动作：pass通过 reject驳回 hide隐藏 offline下架 restore恢复 delete删除 ban封禁',
    before_status TINYINT                  DEFAULT NULL COMMENT '变更前状态',
    after_status  TINYINT                  DEFAULT NULL COMMENT '变更后状态',
    remark        VARCHAR(500)             DEFAULT NULL COMMENT '审核意见/驳回原因',
    auditor_id    BIGINT UNSIGNED          DEFAULT NULL COMMENT '审核人ID（关联 sys_user.id）',
    auditor_name  VARCHAR(50)              DEFAULT NULL COMMENT '审核人名称（冗余展示）',
    created_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '审核时间',
    PRIMARY KEY (id),
    KEY idx_target (target_type, target_id),
    KEY idx_auditor_id (auditor_id),
    KEY idx_created_at (created_at)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '审核记录表';

-- 51. 打赏记录表
CREATE TABLE IF NOT EXISTS reward_record
(
    id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
    order_no       VARCHAR(32)     NOT NULL COMMENT '打赏单号（唯一，列表「打赏单号」列）',
    trade_no       VARCHAR(64)              DEFAULT NULL COMMENT '第三方支付流水号（微信/支付宝）',
    from_user_id   BIGINT UNSIGNED          DEFAULT NULL COMMENT '打赏用户ID（关联 sys_user.id）',
    from_user_name VARCHAR(50)              DEFAULT NULL COMMENT '打赏人名称（列表「打赏者」列）',
    to_user_id     BIGINT UNSIGNED          DEFAULT NULL COMMENT '收款创作者ID（关联 sys_user.id）',
    to_user_name   VARCHAR(50)              DEFAULT NULL COMMENT '创作者名称（列表「创作者」列）',
    target_type    VARCHAR(20)     NOT NULL DEFAULT 'wallpaper' COMMENT '打赏对象类型：wallpaper 壁纸 / post 帖子',
    target_id      BIGINT UNSIGNED          DEFAULT NULL COMMENT '打赏对象ID（按类型关联 wallpaper.id 或 community_post.id）',
    target_name    VARCHAR(200)             DEFAULT NULL COMMENT '打赏对象名称（列表「打赏对象」列）',
    amount         DECIMAL(10, 2)  NOT NULL DEFAULT 0.00 COMMENT '打赏总额（元）',
    fee_rate       DECIMAL(5, 4)   NOT NULL DEFAULT 0.1000 COMMENT '平台抽成比例快照（0.1 表示 10%）',
    platform_fee   DECIMAL(10, 2)  NOT NULL DEFAULT 0.00 COMMENT '平台抽成金额（元）',
    creator_income DECIMAL(10, 2)  NOT NULL DEFAULT 0.00 COMMENT '创作者实收金额（元）= 总额 - 抽成',
    pay_method     VARCHAR(20)              DEFAULT NULL COMMENT '支付方式：微信支付 支付宝 余额',
    status         TINYINT         NOT NULL DEFAULT 0 COMMENT '状态：1已到账 0待支付 2已退款',
    settle_status  TINYINT         NOT NULL DEFAULT 0 COMMENT '结算状态：0未结算 1已结算',
    settle_at      DATETIME                 DEFAULT NULL COMMENT '结算时间',
    refund_at      DATETIME                 DEFAULT NULL COMMENT '退款时间',
    refund_reason  VARCHAR(255)             DEFAULT NULL COMMENT '退款原因',
    remark         VARCHAR(255)             DEFAULT NULL COMMENT '备注（手动录入说明）',
    pay_time       DATETIME                 DEFAULT NULL COMMENT '打赏完成时间（列表「打赏时间」列）',
    created_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间（手动录入时间）',
    updated_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_order_no (order_no),
    KEY idx_from_user (from_user_id),
    KEY idx_to_user (to_user_id),
    KEY idx_target (target_type, target_id),
    KEY idx_status (status),
    KEY idx_pay_time (pay_time)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4 COMMENT = '打赏记录表';
