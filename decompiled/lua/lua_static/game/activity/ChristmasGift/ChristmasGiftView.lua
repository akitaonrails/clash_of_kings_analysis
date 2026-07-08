-- @Author:fenghaibin 
-- @Date: 2020-11-20
-- @Description: 圣诞赠礼主页面
local ChristmasGiftView = class("ChristmasGiftView", PopupBaseView)

function ChristmasGiftView:ctor(tab_idx)
    utils.getExtendClass( "Template_ui" ):create(self,"ChristmasGiftView.ccbi",0,nil,true,
    {"onClickBtnFaq"})
    self:initView(tab_idx)
end

function ChristmasGiftView:initView(tab_idx)
	-- 子页的父结点
	self.m_contentNodes = {self.ui.m_content1,self.ui.m_content2,self.ui.m_content3}
	-- 子页实例
	self.m_contentRoots = {}
	-- 创建子页实例的类路径
	self.m_contentRootNames = self:getContentRoottNames()
	-- 获取子页创建的数据
	self.m_contentDatas = {
        handler(self,self.getBasinData),
		handler(self,self.getBlessData),
		handler(self,self.getLibaoData),
	}
	local ld,id = self:getMgrIns():getLocalData()
	local d2 = ld and ld[1] or '9461526'
	local d3 = ld and ld[2] or '9461527'
    local d4 = ld and ld[3] or '9461528'
    self.m_libaoTabIndex = tab_idx or 3
	self.m_switchNames = { }
    table.append(self.m_switchNames,{getLang(d2),getLang(d3),getLang(d4)})
    
	self:getMgrIns():getRefreshViewEvent():add(self.updateView,self)
	self:getMgrIns():getBowlPrayEvent():add(self.refreshRedDot,self)
	self:getMgrIns():getEvent('resetTabView'):add(self.refreshTabIdx,self)
	local allyAggParam = self:getMgrIns():getAllyAggParam()
	local uuid = allyAggParam and allyAggParam.uuid or nil
	self:getMgrIns():reqData(uuid)
    utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

-- 更新界面
function ChristmasGiftView:updateView(data)
    if table.isNilOrEmpty(data) then
        return
    end
	self.m_data = data
	-- 9461636=彩蛋倒计时已结束
	-- 9461637=不能领取自己发送的彩蛋
	-- 9461638=这个彩蛋领取过了
	if not string.isNilOrEmpty(data.isRewardAgg) then
		local allyAggParam = self:getMgrIns():getAllyAggParam()
		if not table.isNilOrEmpty(allyAggParam) then
			local aggEndTime = atoi(allyAggParam.endTime)
			local curTime = getTimeStamp() * 1000
			local selfUid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
			if curTime > aggEndTime then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("9461636"))
				self:getMgrIns():clearAllyAggParam()
			elseif selfUid == allyAggParam.uid  then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("9461637"))
				self:getMgrIns():clearAllyAggParam()
			elseif data.isRewardAgg == '1' then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("9461638"))
				self:getMgrIns():clearAllyAggParam()
			end
		end
	end

    self:setSwitch()
	self.m_touchGroup:highLight(self.m_libaoTabIndex)
	self:refreshRedDot()
end

function ChristmasGiftView:setSwitch()
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,60,bw},parKey="ChristmasGift"},handler(self,self.toggleIdx))
        self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
	end
end

function ChristmasGiftView:toggleIdx( switchIdx )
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
	self.ui.m_touchBtn:setVisible(switchIdx ~= self.m_libaoTabIndex)
	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		content_node = Drequire(self.m_contentRootNames[switchIdx]):create(t_data)
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentNodes[switchIdx]:addChild(content_node)
	end
end

function ChristmasGiftView:refreshTabIdx( data )
	local idx = table.isNilOrEmpty(data) and 3 or data.tab_idx
	self:runAction(utils.getDelayAction(0.5,function (  )
		self:setToggleIdx(idx)
	end))
end

function ChristmasGiftView:setToggleIdx( switchIdx )
	self:toggleIdx(switchIdx)
	self.m_touchGroup:highLight(switchIdx)
end

function ChristmasGiftView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.ChristmasGift.ChristmasGiftMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ChristmasGiftView:getContentRoottNames(  )
	return {
		"game.activity.ChristmasGift.ChristmasGiftBasin",
        "game.activity.ChristmasGift.ChristmasGiftBless",
		"game.activity.ChristmasGift.ChristmasGiftLibao",
	}
end

function ChristmasGiftView:refreshRedDot(  )
	local btns = self.m_touchGroup:getBtns()
	local canFreeeLottery = self:getMgrIns():canFreeeLottery()
	self.ui.m_redDot:setVisible(canFreeeLottery)
end

function ChristmasGiftView:getLibaoData(  )
	return {}
end

function ChristmasGiftView:getBasinData(  )
	local v_sz = self.ui.m_content1:getContentSize()
	return {data = self.m_data, viewSize = v_sz}
end

function ChristmasGiftView:getBlessData(  )
	local v_sz = self.ui.m_content2:getContentSize()
	return {data = self.m_data, viewSize = v_sz}
end

function ChristmasGiftView:onCleanup()
	self:getMgrIns():getRefreshViewEvent():remove(self.updateView,self)
	self:getMgrIns():getBowlPrayEvent():remove(self.refreshRedDot,self)
	self:getMgrIns():getEvent('resetTabView'):remove(self.refreshTabIdx,self)
	self:getMgrIns():clearAllyAggParam()
end

function ChristmasGiftView:onEnter()
    local nameId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "9461524"
    end
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang(nameId))
end

function ChristmasGiftView:onExit()
end

function ChristmasGiftView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461529")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return ChristmasGiftView