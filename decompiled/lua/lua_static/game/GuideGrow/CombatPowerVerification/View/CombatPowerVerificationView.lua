---------------------------------------------------------------------------------------------
-- 模块 : COK - 战力验证 
-- 描述 : 战力验证 视图
---------------------------------------------------------------------------------------------
local CombatPowerVerificationView = class("CombatPowerVerificationView", PopupBaseView)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function CombatPowerVerificationView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"CombatPowerVerificationView.ccbi",0,nil,true,{
        'onClickClose','onReturnButtonClick'
    })
	self:initView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function CombatPowerVerificationView:initView()
	-- 子页的父结点
	self.m_contentNodes = {self.ui.m_content1,self.ui.m_content2}
	-- 子页实例
	self.m_contentRoots = {}
	-- 创建子页实例的类路径
	self.m_contentRootNames = self:getContentRoottNames()
	-- 获取子页创建的数据
	self.m_contentDatas = {
        handler(self,self.getGuideGrowData),
		handler(self,self.getVerificationData),
	}
	self.m_switchNames = {getLang('52381226'), getLang('52660334')}
    self.m_curIdx = 1

    self:setSwitch()
    return true
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function CombatPowerVerificationView:onEnter()
    self.ui.m_titleTxt:setString(getLang('52381226'))
    UIComponent:call("showPopupView", 1)
end
---------------------------------------------------------------------------------------------
-- setSwitch -- 设置tab按钮
---------------------------------------------------------------------------------------------
function CombatPowerVerificationView:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({
			btn_names=names,
			size_cfg={sw,62,bw},
			parKey="CombatPowerVerificationView"
		}, handler(self,self.toggleIdx))
		local btns = touchGroup:getBtns()
		for _,btn in ipairs(btns) do
			btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Common666_butten_lanyeqian_xiao.png"), CCControlStateNormal)
			btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Common666_butten_chengyeqian_xiao.png"), CCControlStateHighlighted)
			btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Common666_butten_chengyeqian_xiao.png"), CCControlStateDisabled)
		end
        self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end
---------------------------------------------------------------------------------------------
-- toggleIdx -- tab按钮点击回调
---------------------------------------------------------------------------------------------
function CombatPowerVerificationView:toggleIdx( switchIdx )
	local t_data = self.m_contentDatas[switchIdx]()
	if not t_data then
		self.m_touchGroup:highLight(self.m_curIdx or 1)
		return
	end
	self.m_curIdx = switchIdx
	for i,v in ipairs(self.m_contentNodes) do
		v:setVisible( i == switchIdx )
		local content = self.m_contentRoots[i]
		if content and content.onSwitchChanged then
			content:onSwitchChanged(i == switchIdx)
		end
	end
	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		content_node = Drequire(self.m_contentRootNames[switchIdx]):create(t_data)
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentNodes[switchIdx]:addChild(content_node)
	end
end
---------------------------------------------------------------------------------------------
-- getGuideGrowData -- 获取我要变强数据
---------------------------------------------------------------------------------------------
function CombatPowerVerificationView:getGuideGrowData(  )
	local v_sz = self.ui.m_content1:getContentSize()
	return {viewSize = v_sz}
end
---------------------------------------------------------------------------------------------
-- getVerificationData -- 获取战力验证数据
---------------------------------------------------------------------------------------------
function CombatPowerVerificationView:getVerificationData(  )
	local v_sz = self.ui.m_content2:getContentSize()
	return {viewSize = v_sz}
end
---------------------------------------------------------------------------------------------
-- getContentRoottNames -- 获取layer目录
---------------------------------------------------------------------------------------------
function CombatPowerVerificationView:getContentRoottNames(  )
	return {
        "game.GuideGrow.CombatPowerVerification.View.GuideGrowLayer",
		"game.GuideGrow.CombatPowerVerification.View.CombatPowerVerificationLayer",
	}
end
return CombatPowerVerificationView