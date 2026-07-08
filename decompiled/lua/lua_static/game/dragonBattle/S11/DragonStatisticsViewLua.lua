-- s11巨龙战场界面
local DragonStatisticsViewLua = class("DragonStatisticsViewLua",
	function()
		return PopupBaseView:create()
	end
)
DragonStatisticsViewLua.__index = DragonStatisticsViewLua

function DragonStatisticsViewLua:create()
	local view = DragonStatisticsViewLua.new()
	Drequire("game.dragonBattle.S11.DragonStatisticsViewLua_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function DragonStatisticsViewLua:initView()
	self:setIsHDPanel(true)
	CCLoadSprite:call("loadDynamicResourceByName", "activity_ad")
	CCLoadSprite:call("loadDynamicResourceByName", "worldCup_face")
    CCLoadSprite:doResourceByCommonIndex(502, true)
    CCLoadSprite:doResourceByCommonIndex(512, true)
    CCLoadSprite:doResourceByCommonIndex(500, true)
    CCLoadSprite:doResourceByCommonIndex(506, true)

	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
	self.m_data = {}
	self.m_srcData = {}
	self.curSelectedTab = 1

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab1, _lang("140062"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab2, _lang("140064"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab3, _lang("140063"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab4, _lang("140072"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_leaveBtn, _lang("140061"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_managerBtn, _lang("140043"))
	local sf = CCLoadSprite:call("getSF", "57009_ad1.png")
	if sf then
		self.ui.m_dragonBg:initWithSpriteFrame(sf)
	end
	self.ui.m_tab1:setEnabled(false)
	self.ui.m_selectSpr:setVisible(not ActivityController.getInstance():getProperty("isShowLine"))
	
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	self.serverType = serverType
	if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
		local redCamp = GlobalData:call("shared"):getProperty("redCamp")
		local blueCamp = GlobalData:call("shared"):getProperty("blueCamp")
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab2, redCamp.abbr)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab3, blueCamp.abbr)
		self:addBanedProfessionIcon(self.ui.m_tab2, redCamp.beBannedProfession)
		self:addBanedProfessionIcon(self.ui.m_tab3, blueCamp.beBannedProfession)
		
		self.ui.m_ruleBtn:setVisible(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_ruleBtn, _lang("52133286"))
		
		self.ui.m_nodetxt1_1:setString(_lang("52133299"))
		self.ui.m_nodetxt3_0:setString(_lang("52133300"))
		self.ui.m_nodetxt3_1:setString(_lang("52133301"))
		self.ui.m_nodetxt4_1:setString(_lang("52133302"))
		self.ui.m_introTitle:setVisible(true)
	elseif serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
		self.ui.m_introTitle:setVisible(false)
	end
	
	self.dbs11Ctrl.reqDragonBattleFightRank()
	
	if(GlobalData:call("shared"):getProperty("obing")
	   or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL
	   or serverType == ServerType.SERVER_DRAGON_BATTLE
	   or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR) then
		self.ui.m_selectSpr:setScale(0)
		self.ui.m_selectBtn:setVisible(false)
		self.ui.m_introTxt:setVisible(false)
	end
	local leaveBtnPosX = 320
	if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL and GlobalData:call("shared"):getProperty("obing") == false then
		self.ui.m_managerBtn:setVisible(true)
		leaveBtnPosX = 487
	else
		self.ui.m_managerBtn:setVisible(false)
	end
	self.ui.m_leaveBtn:setPositionX(leaveBtnPosX)

	-- view
	local viewBgSize = self.ui.m_viewBg:getContentSize()
	self.ui.m_listContainer:setContentSize(cc.size(viewBgSize.width,viewBgSize.height-400))
	self.m_tabView= cc.TableView:create(self.ui.m_listContainer:getContentSize())
    self.m_tabView:setDirection(kCCScrollViewDirectionVertical)
    self.m_tabView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.m_tabView:setTouchMode(kCCTouchesOneByOne)
    self.m_tabView:setDelegate()
	self.m_tabView:registerScriptHandler(function (table, idx) return self:tableCellSizeForIndex(table, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tabView:registerScriptHandler(function (table, idx) return self:tableCellAtIndex(table, idx)      end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tabView:registerScriptHandler(function (table)      return self:numberOfCellsInTableView(table)   end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tabView:setAnchorPoint(ccp(0, 0))
    self.ui.m_listContainer:addChild(self.m_tabView)
	
	self:setRuleView()

	return true
end

function DragonStatisticsViewLua:onEnter()
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	local isDragonWarmUp = GlobalData:call("shared"):getProperty("isDragonWarmUp")
	if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
		self:setTitleName(getLang("5200016"))
	elseif isDragonWarmUp then
		self:setTitleName(getLang("9711050"))
	else
		self:setTitleName(getLang("140001"))
	end

	self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self:setTouchEnabled(true)
	registerScriptObserver(self, self.getServerData, "MsgDragonBattleFightRankBack")
    registerScriptObserver(self, self.updateData, "DRAGON_STATISTICS_CELL_CLICK")

	self:updateTime(0)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:updateTime()
	end, 1, false))
end

function DragonStatisticsViewLua:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleFightRankBack")
	unregisterScriptObserver(self, "DRAGON_STATISTICS_CELL_CLICK")
	self:setTouchEnabled(false)
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
end

function DragonStatisticsViewLua:onClickTab(pSender, event)
	local tag = pSender:getTag()
	self.curSelectedTab = tag

	for index = 1, 4 do
		self.ui["m_tab"..index]:setEnabled(index~=tag)
	end
	local showIntro = tag == 4
	self.ui.m_listContainer:setVisible(not showIntro)
    self.ui.m_introNode:setVisible(showIntro)
    self.ui.m_bottomNode:setVisible(not showIntro)
	if showIntro then
		return
	end

	self:updateData()
end

function DragonStatisticsViewLua:onRuleClick(pSender, event)
	onFireEvent("openDragonWorldCupRuleView")
end

function DragonStatisticsViewLua:onClickHelpBtn(pSender, event)
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	local faqId = (serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL) and "45265" or "45216"--mark
	local isDragonWarmUp = GlobalData:call("shared"):getProperty("isDragonWarmUp")
	if isDragonWarmUp then
		faqId = "45302"
	end
	FaqHelper:call("showSingleFAQ", "45332")
end

function DragonStatisticsViewLua:onLeaveClick(pSender, event)
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self:leavelDragon()
	else
		local dialogId = (serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL) and "5200143" or "140157"
		if GlobalData:call("shared"):getProperty("obing") then
			dialogId = "140370"
		end
		local function callback()
			self:leavelDragon()
		end
		YesNoDialog:show(getLang(dialogId), callback)
    end
end

function DragonStatisticsViewLua:onManagerClick(pSender, event)
	local managerView = require("game.dragonWorldCup.DragonWorldCupManagerView"):create(true)
	PopupViewController:addPopupInView(managerView)
end

function DragonStatisticsViewLua:leavelDragon()
	if GlobalData:call("shared"):getProperty("obing") then
		ChatController:call("getInstance"):call("leaveDragonObserverChatRoom")
	end
	self.dbs11Ctrl:reqDragonBattleLeave()
end

function DragonStatisticsViewLua:getServerData(param)
	local data = dictToLuaTable(param)
	self.m_srcData = data.rank or {}
	self:updateData()
end

function DragonStatisticsViewLua:updateData()
	self.m_data = {}
	local tag = self.curSelectedTab
	local selfIndex = -1

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	for index = 1, #self.m_srcData do
		local data = self.m_srcData[index]
		if data and tag == 1 then
			if data.id ~= playerInfo:getProperty("uid") then
				table.insert(self.m_data, data)
			else
				selfIndex = index
			end
		elseif data and (tag == 2 or tag == 3) then
			local tCampType = tag == 2 and self.dbs11Ctrl.CampType.RED or self.dbs11Ctrl.CampType.BLUE
			if data and data.campType == tCampType then
				table.insert(self.m_data, data)
			end
		end
	end
	
	table.sort(self.m_data, function(a, b)
		return atoi(a.score) > atoi(b.score)
	end)
	if tag == 1 and selfIndex ~= -1 then
		table.insert(self.m_data, 1, self.m_srcData[selfIndex])
	end

	self.m_tabView:reloadData()
end

function DragonStatisticsViewLua:updateTime()
	local startTime = GlobalData:call("shared"):getProperty("dbFightBeginTime") - getWorldTime()
    local endTime = GlobalData:call("shared"):getProperty("dbFightEndTime") - getWorldTime()
    if startTime > 0 then
        self.ui.m_tipTxt:setString(_lang("140149"))
        self.ui.m_timeTxt:setString(_lang_1("140052", CC_SECTOA(startTime)))
	elseif endTime > 0 then
        self.ui.m_tipTxt:setString(_lang("140148"))
        self.ui.m_timeTxt:setString(_lang_1("140060", CC_SECTOA(endTime)))
	else
        self.ui.m_timeTxt:setString(_lang("140069"))
    end
end

function DragonStatisticsViewLua:addBanedProfessionIcon(btn, profession)
	if profession > 0 and profession <=4 then
		local nodeBan = CCNode:create()
        local jobArr = {"icon_bubing.png", "icon_qibing.png", "icon_gongbing.png", "icon_chebing.png"}
        local jobBg = CCLoadSprite:createSprite("wcs4_ban_profession.png")
        local jobSpr = CCLoadSprite:createSprite(jobArr[profession-1])
        nodeBan:addChild(jobSpr)
        nodeBan:addChild(jobBg)
        btn:addChild(nodeBan)
        nodeBan:setPosition(ccp(20,30))
	end
end

function DragonStatisticsViewLua:tableCellSizeForIndex(tab, idx)
	idx = idx + 1
    if idx > #self.m_data then
        return 0, 0
	end
	local height = self.m_data[idx].flag == "1" and 130 or 75
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		return 1536, height*2.4
	else
		return 640, height
	end
	return 640, 75
end

function DragonStatisticsViewLua:tableCellAtIndex(table, idx)
    if idx >= #self.m_data then
        return nil
    end

    local cell = table:dequeueCell()
    local info = self.m_data[idx+1]
    if idx < #self.m_data then
        if cell then
            cell:setData(info, self.ui.m_listContainer)
        else
            cell = Drequire("game.dragonBattle.S11.DragonStatisticsCellLua"):create(info, self.ui.m_listContainer)
        end
    end
    return cell
end

function DragonStatisticsViewLua:numberOfCellsInTableView(tab)
    return #self.m_data
end

function DragonStatisticsViewLua:cellSizeForTable(tab, idx)
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		return CCSize(1536, 75*2.4)
	else
		return CCSize(640, 75)
	end
end

function DragonStatisticsViewLua:setRuleView()
	local viewBgSize = self.ui.m_viewBg:getContentSize()
	self.ui.m_buildBG:setContentSize(CCSize(viewBgSize.width,viewBgSize.height-630))

	local listWeight = self.ui.m_textNode:getContentSize().width
	local offsetY = viewBgSize.height-680- self.ui.m_textNode:getContentSize().height
	self.ui.m_textNode:setContentSize(CCSize(self.ui.m_textNode:getContentSize().width,viewBgSize.height-680));
	self.ui.m_textNode:setPositionY(self.ui.m_textNode:getPositionY() - offsetY);

    local scrollView = CCScrollView:create(self.ui.m_textNode:getContentSize())
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    scrollView:setPosition(cc.p(0,0))
    self.ui.m_textNode:addChild(scrollView)

	self.ui.m_introTxt:setString(_lang("140081"))
	self.ui.m_introTitle:setString(_lang("140078"))
	self.ui.m_nodetxt1_0:setString(_lang("140072"))
	self.ui.m_nodetxt1_1:setString(_lang("140073"))
	self.ui.m_nodetxt2_0:setString(_lang("140074"))
	self.ui.m_nodetxt2_1:setString(_lang("140075"))
	self.ui.m_nodetxt3_0:setString(_lang("140076"))
	self.ui.m_nodetxt3_1:setString(_lang("140077"))
	self.ui.m_nodetxt4_0:setString(_lang("10200546"))
	self.ui.m_nodetxt4_1:setString(_lang("10200547"))
	
	if GlobalData:call("shared"):getProperty("isDragonWarmUp") then
		self.ui.m_introTitle:setString(_lang("9711103"))
		self.ui.m_nodetxt1_0:setString(_lang("9711097"))
		self.ui.m_nodetxt1_1:setString(_lang("9711098"))
		self.ui.m_nodetxt2_0:setString(_lang("9711099"))
		self.ui.m_nodetxt2_1:setString(_lang("9711100"))
		self.ui.m_nodetxt3_0:setString(_lang("9711101"))
		self.ui.m_nodetxt3_1:setString(_lang("9711102"))
		self.ui.m_nodetxt4_0:setString(_lang("10200546"))
		self.ui.m_nodetxt4_1:setString(_lang("10200547"))
	end
	
 	if self.serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
		self.ui.m_nodetxt1_1:setString(_lang("52525661"))
		self.ui.m_nodetxt2_1:setString(_lang("52525662"))
		self.ui.m_nodetxt3_1:setString(_lang("52525663"))
		self.ui.m_nodetxt3_0:setString(_lang("10200546"))
	end

	self.ui.m_tNode1:removeFromParent()
	self.ui.m_tNode2:removeFromParent()
	self.ui.m_tNode3:removeFromParent()
	self.ui.m_tNode4:removeFromParent()
	
	local textH1 = self.ui.m_nodetxt1_1:getContentSize().height*self.ui.m_nodetxt1_1:getScaleY() + 48--getOriginScaleY
	local textH2 = self.ui.m_nodetxt2_1:getContentSize().height*self.ui.m_nodetxt2_1:getScaleY() + 48
	local textH3 = self.ui.m_nodetxt3_1:getContentSize().height*self.ui.m_nodetxt3_1:getScaleY() + 48
	local textH4 = self.ui.m_nodetxt4_1:getContentSize().height*self.ui.m_nodetxt4_1:getScaleY() + 48
	local totalH = textH1 + textH2 + textH3 + textH4
	local temp = totalH - 15
	self.ui.m_tNode1:setPositionY(temp)
	temp = temp - textH1
	self.ui.m_tNode2:setPositionY(temp)
	temp = temp - textH2
	self.ui.m_tNode3:setPositionY(temp)
	
	scrollView:addChild(self.ui.m_tNode1)
	scrollView:addChild(self.ui.m_tNode2)
	scrollView:addChild(self.ui.m_tNode3)
	if (self.serverType ~= ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR) then
		temp = temp - textH3
		self.ui.m_tNode4:setPositionY(temp)
		scrollView:addChild(self.ui.m_tNode4)
	end
	
	scrollView:setContentSize(CCSize(self.ui.m_textNode:getContentSize().width,totalH))
	scrollView:setContentOffset(ccp(0, self.ui.m_textNode:getContentSize().height - totalH))
	self.scrollView = scrollView
end

function DragonStatisticsViewLua:onClickClose()
    self:call("closeSelf")
end

return DragonStatisticsViewLua
