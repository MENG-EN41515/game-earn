-- =============================================
-- 游赚宝 数据库结构 (Supabase / PostgreSQL)
-- =============================================

-- 1. 用户表
CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  phone TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  nickname TEXT DEFAULT '',
  avatar_emoji TEXT DEFAULT '🎮',
  balance DECIMAL(10,2) DEFAULT 0.00,
  total_earnings DECIMAL(10,2) DEFAULT 0.00,
  task_count INTEGER DEFAULT 0,
  invite_count INTEGER DEFAULT 0,
  invite_code TEXT UNIQUE DEFAULT substring(gen_random_uuid()::text, 1, 8),
  invited_by TEXT DEFAULT '',
  level INTEGER DEFAULT 1,
  alipay_account TEXT DEFAULT '',
  real_name TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  last_login TIMESTAMPTZ DEFAULT NOW()
);

-- 2. 任务表
CREATE TABLE IF NOT EXISTS public.tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  company TEXT DEFAULT '',
  icon TEXT DEFAULT '🎮',
  description TEXT DEFAULT '',
  reward DECIMAL(10,2) NOT NULL,
  down_count TEXT DEFAULT '1万+',
  level_required TEXT DEFAULT '0级',
  time_estimate TEXT DEFAULT '5分钟',
  category TEXT DEFAULT 'game',
  is_hot BOOLEAN DEFAULT false,
  is_new BOOLEAN DEFAULT true,
  is_high BOOLEAN DEFAULT false,
  is_easy BOOLEAN DEFAULT false,
  is_active BOOLEAN DEFAULT true,
  steps JSONB DEFAULT '[]',
  rules JSONB DEFAULT '[]',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. 提现记录表
CREATE TABLE IF NOT EXISTS public.withdrawals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  real_name TEXT NOT NULL,
  alipay_account TEXT NOT NULL,
  status TEXT DEFAULT 'pending',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  processed_at TIMESTAMPTZ
);

-- 4. 收益记录表
CREATE TABLE IF NOT EXISTS public.earnings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  task_id UUID,
  task_name TEXT DEFAULT '',
  amount DECIMAL(10,2) NOT NULL,
  type TEXT DEFAULT 'task',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. 邀请记录表
CREATE TABLE IF NOT EXISTS public.invites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  inviter_id UUID NOT NULL,
  invitee_phone TEXT NOT NULL,
  invitee_id UUID,
  reward DECIMAL(10,2) DEFAULT 8.88,
  status TEXT DEFAULT 'pending',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. 用户任务进度表
CREATE TABLE IF NOT EXISTS public.user_tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  task_id UUID NOT NULL,
  status TEXT DEFAULT 'doing',
  screenshot_url TEXT DEFAULT '',
  submitted_at TIMESTAMPTZ,
  approved_at TIMESTAMPTZ,
  reward DECIMAL(10,2),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- Row Level Security (RLS) - 启用安全策略
-- =============================================

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.withdrawals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.earnings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_tasks ENABLE ROW LEVEL SECURITY;

-- 任务表：所有人可读
CREATE POLICY "tasks_select" ON public.tasks FOR SELECT USING (true);

-- 用户表：用户只能读写自己的数据
CREATE POLICY "users_select_own" ON public.users FOR SELECT USING (auth.uid() = id);
CREATE POLICY "users_update_own" ON public.users FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "users_insert_anonymous" ON public.users FOR INSERT WITH CHECK (true);

-- 提现记录：用户只能读写自己的
CREATE POLICY "withdrawals_select_own" ON public.withdrawals FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "withdrawals_insert_own" ON public.withdrawals FOR INSERT WITH CHECK (auth.uid() = user_id);

-- 收益记录：用户只能读写自己的
CREATE POLICY "earnings_select_own" ON public.earnings FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "earnings_insert_own" ON public.earnings FOR INSERT WITH CHECK (auth.uid() = user_id);

-- 邀请记录：用户只能读写自己的
CREATE POLICY "invites_select_own" ON public.invites FOR SELECT USING (auth.uid() = inviter_id);
CREATE POLICY "invites_insert_own" ON public.invites FOR INSERT WITH CHECK (auth.uid() = inviter_id);

-- 用户任务：用户只能读写自己的
CREATE POLICY "user_tasks_select_own" ON public.user_tasks FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "user_tasks_insert_own" ON public.user_tasks FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "user_tasks_update_own" ON public.user_tasks FOR UPDATE USING (auth.uid() = user_id);

-- =============================================
-- 初始化示例任务数据
-- =============================================

INSERT INTO public.tasks (name, company, icon, description, reward, down_count, level_required, time_estimate, is_hot, is_new, is_high, is_easy, steps, rules) VALUES
('王者荣耀', '腾讯游戏', '👑', '试玩并达到指定段位', 8.88, '200万+', '30级', '3-5分钟', true, false, false, false,
 '[{"step":"点击领取任务"},{"step":"下载并安装王者荣耀"},{"step":"注册新账号并登录"},{"step":"完成新手任务达到30级"},{"step":"截图提交审核"}]',
 '[{"rule":"仅限新账号参与"},{"rule":"任务有效期72小时"},{"rule":"禁止使用模拟器"},{"rule":"截图需包含角色信息"}]'),
('原神', '米哈游', '🌟', '试玩达到指定等级', 12.00, '150万+', '35级', '5-10分钟', false, true, false, false,
 '[{"step":"点击领取任务"},{"step":"下载安装原神"},{"step":"注册米哈游通行证"},{"step":"冒险等级达到35级"},{"step":"提交角色信息截图"}]',
 '[{"rule":"仅限新账号参与"},{"rule":"需实名认证后完成"},{"rule":"任务有效期48小时"},{"rule":"同一IP仅限一单"}]'),
('蛋仔派对', '网易游戏', '🥚', '简单试玩任务', 5.00, '80万+', '15级', '2-3分钟', false, false, false, true,
 '[{"step":"点击领取任务"},{"step":"下载安装蛋仔派对"},{"step":"完成新手教程"},{"step":"达到15级"},{"step":"截图提交"}]',
 '[{"rule":"新账号参与"},{"rule":"任务有效期24小时"},{"rule":"截图需清晰"}]'),
('和平精英', '腾讯游戏', '🎖️', '试玩达到指定段位', 10.00, '180万+', '25级', '4-6分钟', true, false, false, false,
 '[{"step":"下载安装和平精英"},{"step":"注册账号并登录"},{"step":"完成实名认证"},{"step":"排位达到黄金段位"},{"step":"截图提交"}]',
 '[{"rule":"新账号首次参与"},{"rule":"禁止使用外挂"},{"rule":"任务有效期72小时"},{"rule":"需绑定手机号"}]'),
('崩坏：星穹铁道', '米哈游', '🚀', '试玩达到指定等级', 15.00, '120万+', '45级', '6-10分钟', false, true, true, false,
 '[{"step":"领取任务后下载"},{"step":"安装并注册账号"},{"step":"开拓等级达到45级"},{"step":"提交截图审核"}]',
 '[{"rule":"新账号参与"},{"rule":"需完成新手任务"},{"rule":"禁止使用外挂"},{"rule":"任务有效期72小时"}]'),
('英雄联盟手游', '腾讯游戏', '⚔️', '试玩达到指定等级', 9.99, '90万+', '20级', '4-7分钟', true, false, false, false,
 '[{"step":"下载安装LOL手游"},{"step":"注册英雄联盟账号"},{"step":"完成新手教程"},{"step":"达到20级"},{"step":"截图提交"}]',
 '[{"rule":"仅限新账号"},{"rule":"需绑定微信"},{"rule":"禁止开小号"},{"rule":"任务有效期48小时"}]'),
('我的世界', '网易游戏', '🧱', '简单试玩任务', 4.50, '100万+', '20级', '2-4分钟', false, false, false, true,
 '[{"step":"下载安装游戏"},{"step":"注册网易账号"},{"step":"完成新手任务"},{"step":"达到20级"},{"step":"截图提交"}]',
 '[{"rule":"新账号参与"},{"rule":"禁止使用MOD作弊"},{"rule":"任务有效期48小时"}]'),
('迷你世界', '迷你玩科技', '🏠', '简单试玩任务', 3.88, '50万+', '15级', '2-3分钟', false, true, false, true,
 '[{"step":"下载安装迷你世界"},{"step":"注册账号"},{"step":"达到15级"},{"step":"截图提交"}]',
 '[{"rule":"新账号参与"},{"rule":"禁止脚本挂机"},{"rule":"截图需清晰"}]');
