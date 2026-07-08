---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 联盟展示视图
---------------------------------------------------------------------------------------------
local fontColor_unselect = cc.c3b(166, 171, 176)
local fontColor_select = cc.c3b(251, 235, 187)

local PveAllianceView = class("PveAllianceView", cc.Layer)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveAllianceView:ctor(viewSize)
	CCLoadSprite:call("loadDynamicResourceByName", "PveBattleReport_face")
    utils.getExtendClass( "Template_ui" ):create(self,"PveAllianceView.ccbi",0,viewSize,true,{
        'onClickClose'
    })
	self:initView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function PveAllianceView:initView()
	-- 子页的父结点
	self.m_contentNodes = {self.ui.m_content1,self.ui.m_content2,self.ui.m_content3}
	-- 子页实例
	self.m_contentRoots = {}
	-- 创建子页实例的类路径
	self.m_contentRootNames = self:getContentRoottNames()
	-- 获取子页创建的数据
	self.m_contentDatas = {
        handler(self,self.getAllianceMemberData),
		handler(self,self.getAllianceCollectData),
		handler(self,self.getAllianceTeckData),
	}
	-- self.m_switchNames = {getLang('115266'), getLang('139081'), getLang('151447')}
	self.m_switchNames = {getLang('115266')}
    self.m_curIdx = 1

    self:setSwitch()
    return true
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveAllianceView:onEnter()
    self.ui.m_titleTxt:setString(getLang('52630006'))
	local function keyBackListener(keyCode, event)
        self:onAndroidKeyBack(keyCode, event)
	end
	self.m_listerner = cc.EventListenerKeyboard:create()
    self.m_listerner:registerScriptHandler(keyBackListener, cc.Handler.EVENT_KEYBOARD_RELEASED)
	cc.Director:getInstance():getEventDispatcher():addEventListenerWithSceneGraphPriority(self.m_listerner, self)
end

function PveAllianceView:onExit()
	cc.Director:getInstance():getEventDispatcher():removeEventListener(self.m_listerner)
end
---------------------------------------------------------------------------------------------
-- setSwitch -- 设置tab按钮
---------------------------------------------------------------------------------------------
function PveAllianceView:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({
			btn_names=names,
			size_cfg={sw,62,bw},
			parKey="PveAllianceView",
			fc_cfg = {fontColor_unselect,20}
		},handler(self,self.toggleIdx))

        local btns = touchGroup:getBtns()
        for _,btn in ipairs(btns) do
            btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "EquipPVE_btn_01.png"), CCControlStateNormal)
            btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "EquipPVE_btn_01.png"), CCControlStateHighlighted)
            btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "EquipPVE_btn_02.png"), CCControlStateDisabled)
        end

        self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
		self:setTouchGroupFontColor(1)
	end
end
---------------------------------------------------------------------------------------------
-- toggleIdx -- tab按钮点击回调
---------------------------------------------------------------------------------------------
function PveAllianceView:toggleIdx( switchIdx )
	self:setTouchGroupFontColor(switchIdx)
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
function PveAllianceView:setTouchGroupFontColor( idx )
	if not self.m_touchGroup then
		return
	end
    for i,v in ipairs(self.m_touchGroup.m_btns) do
        local txt = v.m_btnTxt
        if txt then
            txt:setColor(idx == i and fontColor_select or fontColor_unselect)
        end
    end
end
---------------------------------------------------------------------------------------------
-- getAllianceMemberData -- 获取联盟成员数据
---------------------------------------------------------------------------------------------
function PveAllianceView:getAllianceMemberData(  )
	local v_sz = self.ui.m_content1:getContentSize()
	return {viewSize = v_sz}
end
---------------------------------------------------------------------------------------------
-- getAllianceCollectData -- 获取联盟收集数据
---------------------------------------------------------------------------------------------
function PveAllianceView:getAllianceCollectData(  )
	local v_sz = self.ui.m_content2:getContentSize()
	return {viewSize = v_sz}
end
---------------------------------------------------------------------------------------------
-- getAllianceTeckData -- 获取联盟科技数据
---------------------------------------------------------------------------------------------
function PveAllianceView:getAllianceTeckData(  )
	local v_sz = self.ui.m_content3:getContentSize()
	return {viewSize = v_sz}
end
---------------------------------------------------------------------------------------------
-- getContentRoottNames -- 获取layer目录
---------------------------------------------------------------------------------------------
function PveAllianceView:getContentRoottNames(  )
	return {
		"game.PVE2023.PveAlliance.View.PveAllianceMemberLayer",
		"game.PVE2023.PveAlliance.View.PveAllianceCollectLayer",
		"game.PVE2023.PveAlliance.View.PveAllianceTechLayer",
	}
end
---------------------------------------------------------------------------------------------
-- onClickClose -- 退出视图
---------------------------------------------------------------------------------------------
function PveAllianceView:onClickClose()
    self:removeFromParent()
end

function PveAllianceView:onAndroidKeyBack(keyCode, event)
    if keyCode == cc.KeyCode.KEY_ESCAPE then
        self:removeFromParent()
    end
end

return PveAllianceView
