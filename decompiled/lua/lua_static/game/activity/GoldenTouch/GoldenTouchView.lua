-- @Author:fenghaibin 
-- @Date: 2021-03-25
-- @Description: 点石成金 主页面

local GoldenTouchView = class('GoldenTouchView', PopupBaseView)

function GoldenTouchView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"GoldenTouchView.ccbi",0,nil,true,
    {"onClickBtnFaq", "onBtnTab1", "onBtnTab2"})
	self:initView()
end

function GoldenTouchView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.GoldenTouch.GoldenTouchMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function GoldenTouchView:initView()
	-- 子页的父结点
	self.m_contentNodes = {self.ui.m_content1,self.ui.m_content2}
	-- 子页实例
	self.m_contentRoots = {}
	-- 创建子页实例的类路径
	self.m_contentRootNames = self:getContentRoottNames()
	-- 获取子页创建的数据
	self.m_contentDatas = {
        handler(self,self.getDrawData),
		handler(self,self.getRecycleData),
	}
    
	local btns = {
		{self.ui.m_tabBtn1, getLang('52145674') },
        {self.ui.m_tabBtn2, getLang('52145680') },
	}
	for i,v in ipairs(btns) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end

	self:updateView()
    return true
end

-- 更新界面
function GoldenTouchView:updateView()
	self:toggleIdx(1)
end

function GoldenTouchView:toggleIdx( switchIdx )
	local t_data = self.m_contentDatas[switchIdx]()
	self.m_curIdx = switchIdx
	for i,v in ipairs(self.m_contentNodes) do
		v:setVisible( i == switchIdx )
		local content_node = self.m_contentRoots[i]
		if content_node and content_node.onSwitchChanged then
			content_node:onSwitchChanged(i == switchIdx)
		end
	end
	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		content_node = Drequire(self.m_contentRootNames[switchIdx]):create(t_data)
		self.m_contentRoots[switchIdx] = content_node
		self.m_contentNodes[switchIdx]:addChild(content_node)
	end
	self.ui.m_tabBtn1:setVisible(self.m_curIdx == 2)
	self.ui.m_tabBtn2:setVisible(self.m_curIdx == 1)
end

function GoldenTouchView:getContentRoottNames(  )
	return {
        "game.activity.GoldenTouch.GoldenTouchDraw",
		"game.activity.GoldenTouch.GoldenTouchRecycle",
	}
end

function GoldenTouchView:getDrawData(  )
	local v_sz = self.ui.m_content1:getContentSize()
	return {viewSize = v_sz, parentIns = self}
end

function GoldenTouchView:getRecycleData(  )
	local v_sz = self.ui.m_content2:getContentSize()
	return {viewSize = v_sz, parentIns = self}
end

function GoldenTouchView:onCleanup()
end

function GoldenTouchView:onEnter()
    local nameId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "52145667"
    end
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang(nameId))
end

function GoldenTouchView:onExit()
end

function GoldenTouchView:onClickBtnFaq()
	local descId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getMgrIns():getActId(), "desc")
    if string.isNilOrEmpty(descId) then
        descId = "52145679"
    end
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang(descId)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function GoldenTouchView:onBtnTab1(pSender)
	if utils.delayClickBtn( pSender, 0.5, true ) 
	or self.m_curIdx == 1 then
		return
	end
	self:toggleIdx(1)
end

function GoldenTouchView:onBtnTab2(pSender)
	if utils.delayClickBtn( pSender, 0.5, true )
	or self.m_curIdx == 2 then
		return
	end
	self:toggleIdx(2)
end

return GoldenTouchView