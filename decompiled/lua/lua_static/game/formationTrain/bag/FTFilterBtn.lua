-- @Author: haoyanwei
-- @Date:   2020-02-11 11:57:07
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-02-28 10:14:20
-- 筛选上的按钮
local FTFilterBtn = class('FTFilterBtn', cc.Node)

local NameConfig = {
	quality = {--品质
		'111734','111734','111735','111736','111737'
	},
	combination = {--套装
		[1] = '9712276',
		[2] = '9712277',
		[3] = '9712278',
		[4] = '9712279',
		[5] = '164443',
		[6] = '164444',
		[7] = '164445',
		[8] = '164446'
	},
	position = {--位置
		'9711890','9711890','9711890','9711890','9711890','9711890','9711890','9711890'
	},
	wear_lock = {--穿戴锁定
		'9711892','9711893','9711894','9711895'--未穿戴  穿戴  未解锁  解锁
	},
	extra_group = {--额外属性兵种
		[1] = '9712276',
		[2] = '9712277',
		[3] = '9712278',
		[4] = '9712279',
		[5] = '164443',
		[6] = '164444',
		[7] = '164445',
		[8] = '164446'
	}
}

function FTFilterBtn:create( key,value,selects )
	local node = FTFilterBtn.new()
	node:setAnchorPoint(ccp(0, 0))
	CCBLoadFile('FTFilterBtn', node)
	node:initView(key,value,selects)
	return node
end

function FTFilterBtn:initView( key,value,selects )
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.m_key = key
    self.m_value = value
    self.m_selects = selects --选中的

    self.m_btn:setSwallowsTouches(false)
    local name = getLang(NameConfig[key][value])
    if key == 'position' then 
    	name = getLang(NameConfig[key][value], value)
    end
    self.m_lbl:setString(name)
    self:setState()
end

function FTFilterBtn:reset( selects )
	-- 重置
	self.m_selects = selects
	self:setState()
end

function FTFilterBtn:setState(  )
	-- 设置按钮的状态
	local dic = self.m_selects[self.m_key] or {}
	self.m_selects[self.m_key] = dic
	local state = dic[self.m_value]
	if state then
		--选中
		self.m_sprBg:setSpriteFrame(CCLoadSprite:call("loadResource", "ft_filter_btn2.png"))
		self.m_lbl:setColor(cc.c3b(167, 219, 245))
	else
		self.m_sprBg:setSpriteFrame(CCLoadSprite:call("loadResource", "ft_filter_btn1.png"))
		self.m_lbl:setColor(cc.c3b(126, 138, 144))
	end
end

function FTFilterBtn:onClickBtn(  )
	-- 点击button
	local dic = self.m_selects[self.m_key] or {}
	self.m_selects[self.m_key] = dic
	dic[self.m_value] = not dic[self.m_value]
	if not dic[self.m_value] then
		dic[self.m_value] = nil
	end
	self:setState()
end

function FTFilterBtn:onEnter( ... )
	-- body
end

function FTFilterBtn:onExit( ... )
	-- body
end

return FTFilterBtn