-- @Author:fenghaibin 
-- @Date: 2021-11-03
-- @Description: 翻倍活动主页面
local FlopGiftView = class("FlopGiftView", PopupBaseView)

function FlopGiftView:ctor(tab_idx)
    -- utils.getExtendClass( "Template_ui" ):create(self,"FlopGiftView.ccbi",0,nil,true,
    -- {"onClickBtnFaq"})
     
	local winSize = GlobalDataCtr.getContentSizeByCokPayment(self)
     
	-- local offestY = 66
	-- if winSize.height < 1336 then
	-- 	offestY = 66 * (1336/winSize.height)
	-- end 
	local path = "game.activity.FlopGift.FlopGiftView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,self,0,winSize,66,"m_rootNode")
    
	
    self:initView(tab_idx)
end  

function FlopGiftView:initView(tab_idx)
     
	local winSize = cc.Director:getInstance():getIFWinSize()

	if winSize.height < 1200  and GlobalDataCtr.isOpenCokPayment() then
		
		self.ui.m_topRoot:setPositionY(self.ui.m_topRoot:getPositionY() + 50)
		self.ui.m_content1:setPositionY(self.ui.m_content1:getPositionY() + 50)
		self.ui.m_content2:setPositionY(self.ui.m_content2:getPositionY() + 50)
	end 
	-- 子页的父结点
	self.m_contentNodes = {self.ui.m_content1,self.ui.m_content2}
	-- 子页实例
	self.m_contentRoots = {}
	-- 创建子页实例的类路径
	self.m_contentRootNames = self:getContentRoottNames()
	-- 获取子页创建的数据
	self.m_contentDatas = {
		handler(self,self.getBuyData),
        handler(self,self.getLibaoData),
	}
	local ld,id = self:getMgrIns():getLocalData()
	self.m_switchNames = {getLang('351340'), getLang('351341')}
	if not table.isNilOrEmpty(ld) then
		local temp = {}
		for index, value in ipairs(ld) do
			temp[index] = getLang(value)
		end
		self.m_switchNames = temp
	end
    
	self:getMgrIns():getEvent('updateView'):add(self.updateView,self)
	self:getMgrIns():reqData()
	-- self:updateView()
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

-- 更新界面
function FlopGiftView:updateView(data)
    if table.isNilOrEmpty(data) then
        return
    end
	self.m_data = data
    self:setSwitch()
end

  
function FlopGiftView:onCleanup()
end 
function FlopGiftView:setSwitch()
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,60,bw},parKey="FlopGift"},handler(self,self.toggleIdx))
        self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end

function FlopGiftView:toggleIdx( switchIdx )
	if not self.m_contentDatas[switchIdx] then
		return
	end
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

function FlopGiftView:setToggleIdx( switchIdx )
	self:toggleIdx(switchIdx)
	self.m_touchGroup:highLight(switchIdx)
end

function FlopGiftView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.FlopGift.FlopGiftMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function FlopGiftView:getContentRoottNames(  )
	return {
		"game.activity.FlopGift.FlopGiftBuy",
        "game.activity.FlopGift.FlopGiftLibao",
	}
end

function FlopGiftView:getLibaoData(  )
	local v_sz = self.ui.m_content1:getContentSize()
	return {data = self.m_data, viewSize = v_sz}
end

function FlopGiftView:getBuyData(  )
	local v_sz = self.ui.m_content2:getContentSize()
	return {data = self.m_data, viewSize = v_sz}
end

function FlopGiftView:onCleanup()
	self:getMgrIns():getEvent('updateView'):remove(self.updateView,self)
end

function FlopGiftView:onEnter()
	registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "351338"
    end
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang(nameId))
	self:updateTimer()
end

function FlopGiftView:onExit()
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function FlopGiftView:payFinished()
    self:getMgrIns():reqData()
end

function FlopGiftView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("351346")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function FlopGiftView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
        end
    end)
end

return FlopGiftView