--[[ 
	英雄列表：殿堂/监狱/墓地
 ]]
local HeroListView = class("HeroListView", function()
        return PopupBaseView:create()
    end
)
HeroListView.__index = HeroListView

local HeroManager = require("game.hero.HeroManager")
local NewHeroListManager = Drequire("game.hero.NewUI.NewHeroListManager")
local HeroBuffManager = require('game.hero.NewUI_v2.HeroBuffManager')
local HeroBuffInfoCell = Drequire('game.hero.NewUI_v2.HeroBuffInfoCell')

local entrance = NewHeroListEntrance.HallOfHero -- 入口有：主界面、墓地、监狱
local column = 4 -- HeadCell列数
local v_tabIndex = 0
---------------------------信息 Start ---------------------------
local HeroInfoRefreshCmd = class("HeroInfoRefreshCmd", LuaCommandBase)
function HeroInfoRefreshCmd.create()
    local ret = HeroInfoRefreshCmd.new()
    ret:initWithName("heroOffice.refreshExp")
    return ret
end

function HeroInfoRefreshCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("HeroInfoRefreshCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    -- CCSafeNotificationCenter:postNotification("Hero_Info_Refresh_MainList",params)
    return true
end
--------------------------- 信息 End ---------------------------

------------------------------------------ HeroListView Start --------------------------------------------
HeroListView.sourceData = nil
function HeroListView:create(entranceType)
	local view = HeroListView.new()
	Drequire("game.hero.NewUI_v2.HeroListView_ui"):create(view, 1)
	if view:initView(entranceType) == false then
		return nil
	end
  	return view
end

function HeroListView:initView(entranceType)
    if FunOpenController:isUnlock("fun_heroRecruitment", true) == false then
        return false
    end
	if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
		CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
	end
	local isLoadHero2 = CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face")
	CCLoadSprite:call("doResourceByCommonIndex", 3, true)
	self.heroPowerControl = require('game.hero.HeroPowerController'):getInstance()
  	entrance = entranceType
    if not self:checkCanOpen() then
    	return false
    end
	-- 初始化 技能类型 默认全部选中
	self.m_skillType = {}
	for i = 1, 6, 1 do
		self.m_skillType[i] = true
	end
	--reload保留原来的offset
	self.ui.m_tableViewBuff._saveOriginOffset = true

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , false)

    if entrance == NewHeroListEntrance.HallOfHero then
		self.ui.m_tabLabelAll:setString(getLang('169622'))			-- 所有
		self.ui.m_tabLabelCombat:setString(getLang('169624'))		-- 战斗
		self.ui.m_tabLabelDev:setString(getLang('169625'))			-- 发展
		self.ui.m_tabLabelSupport:setString(getLang('169626'))		-- 辅助
    
	    self.ui.m_descLabel:setString(getLang("169737"))

		local heroBuff = CCCommonUtilsForLua:isFunOpenByKey('hero_buff')
		self.ui.m_nodeBuff:setVisible(heroBuff)
		self.ui.m_tipsNodeBuff:setVisible(heroBuff)
		self.ui.m_tableView:setVisible(not heroBuff)
		self.ui.m_nodeBottom:setVisible(not heroBuff)
		self:showTipView(false)
	elseif entrance == NewHeroListEntrance.Prison then
		self.ui.m_descLabel:setString(getLang("169740"))
		self.ui.m_btnReleaseAll:setVisible(true);
	elseif entrance == NewHeroListEntrance.Graveyard then
		self.ui.m_descLabel:setString(getLang("169741"))
	end

	if entrance == NewHeroListEntrance.Prison or entrance == NewHeroListEntrance.Graveyard then
		self.ui.m_nodeBuff:setVisible(false)
		self.ui.m_tipsNodeBuff:setVisible(false)
		
		self.ui.m_tabsNode:setVisible(false)
		local tabHeight = self.ui.m_tabsNode:getContentSize().height
		local viewSize = self.ui.m_tableView:getViewSize()
		viewSize = CCSize(viewSize.width, tabHeight + viewSize.height)
		self.ui.m_tableView:setContentSize(viewSize)
		self.ui.m_tableView:setViewSize(viewSize)
	end
	local pNode = self.ui.m_tabsNodeNew:getParent()
	self.ui.m_tabsNodeNew:removeFromParent()
	pNode:addChild(self.ui.m_tabsNodeNew)
	self.m_isShowSortView = false
	self.m_selectSortType = 2
	if self.heroPowerControl:isOpenNewHeroView() then
		self.ui.m_tabsNode:setVisible(false)
		self.ui.m_tabsNodeNew:setVisible(true)
		self.ui.m_nodeBottom:setVisible(false)
		local viewSize = self.ui.m_tableView:getViewSize()
		self.ui.m_tableView:setViewSize(cc.size(viewSize.width, viewSize.height + self.ui.m_nodeBottom:getContentSize().height))
		self.ui.m_tableView:setPositionY(5)
	else
		self.ui.m_tabsNode:setVisible(true)
		self.ui.m_tabsNodeNew:setVisible(false)
	end

	if entrance == NewHeroListEntrance.Prison or entrance == NewHeroListEntrance.Graveyard then
		self.ui.m_tabsNodeNew:setVisible(false)
		self.ui.m_tabsNode:setVisible(false)
	end

	self.m_sortText = {getLang("53110081"), getLang("53110082"), getLang("53110083"), getLang("53110084")}
	for i = 1, 4 do
        self.ui["m_lblSortType"..i]:setString(self.m_sortText[i])
    end
	-- 英雄官职
	-- CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnOfficial, getLang("169739"))	--169739=官职技能
	-- 一键释放俘虏
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnReleaseAll, getLang("5503015"))
	local cmd = HeroInfoRefreshCmd.create()
    cmd:send()

    --骑士之剑
    local sokControl = require('game.swordOfKnight.SwordOfKnightController').getInstance()
    self.ui.m_btnSOK:setVisible(sokControl:checkIsOpenByType())

    return true
end

function HeroListView:getHeroObtainCount()
	local count = 0
	for k,v in pairs(HeroManager.getHeroInfo() or {}) do
		if v and v.obtain then
			count = count + 1
		end
	end
	return count
end

function HeroListView:getHeroSlotHintKey(type, level)
	local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
	local key = string.format("HeroSlotHint%s_%d_%d", uid, type, level)
	return key
end

function HeroListView:checkCanOpen()
	Dprint("HeroListView:checkCanOpen entrance is "..entrance)
	if entrance == NewHeroListEntrance.Prison then
		local prisonInfo = HeroManager.getPrisonerInfo()
		dump(prisonInfo, "HeroListView:checkCanOpen")
		if table_is_empty(prisonInfo) then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("164933"))
			return false
		else
			return true
		end
	elseif entrance == NewHeroListEntrance.Graveyard then
		local flag = false
		for k,v in pairs(HeroManager.getHeroInfo()) do
			if v.state == HeroState.Dead then
				flag = true
				break
			end
		end
		if not flag then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("164934"))
			return false
		else
			return true
		end
	else
		return true
	end
end

function HeroListView:cellSizeForTable(tab, idx)
    if self.sourceData and self.sourceData[idx+1].type == 0 then
        return 640,230
    else
        return 640,60
    end
end

function HeroListView:refreshView( tabIndex )
	if entrance == NewHeroListEntrance.HallOfHero then
		v_tabIndex = tabIndex
		self.ui.m_tabAll:setEnabled(tabIndex ~= 0)
		self.ui.m_tabCombat:setEnabled(tabIndex ~= 1)
		self.ui.m_tabDev:setEnabled(tabIndex ~= 2)
		self.ui.m_tabSupport:setEnabled(tabIndex ~= 3)

		-- 设置页签颜色
		local colorNormal = cc.c3b(170, 177, 181)
		local colorSelect = cc.c3b(255, 255, 255)
		self.ui.m_tabLabelAll:setColor(tabIndex == 0 and colorSelect or colorNormal)
		self.ui.m_tabLabelCombat:setColor(tabIndex == 1 and colorSelect or colorNormal)
		self.ui.m_tabLabelDev:setColor(tabIndex == 2 and colorSelect or colorNormal)
		self.ui.m_tabLabelSupport:setColor(tabIndex == 3 and colorSelect or colorNormal)

		-- 栏位红点
		local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_HALLOFHERO)  --英雄殿堂
		local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
		if buildInfo then
			local buildPara = buildInfo:getProperty("para")
			if table.isNilOrEmpty(buildPara) == false then
				local count = self:getHeroObtainCount()
				local max = atoi(buildPara[1])
				if count >= max then
					local buildLevel = buildInfo:getProperty("level")
					local maxBuildLv = GlobalData:call("shared"):getProperty("MaxBuildLv")
					if buildLevel < maxBuildLv then
						self.m_slotKey = self:getHeroSlotHintKey(0, buildLevel)
						self.ui.m_sprSlotPoint:setVisible(true)
					elseif FunBuildController:call("checkOpenUpstar", FUN_BUILD_HALLOFHERO) then
						local starNum = buildInfo:getProperty("starNum")
						local starMax = buildInfo:getProperty("starMax")
						if starNum < starMax then
							self.m_slotKey = self:getHeroSlotHintKey(1, starNum)
						end
					end
					
					if self.m_slotKey then
						local isHint = CCUserDefault:sharedUserDefault():getBoolForKey(self.m_slotKey, true)
						self.ui.m_sprSlotPoint:setVisible(isHint)
					end
				end
			end
		end
	end

	local tableView = nil
	if self.ui.m_tableView:isVisible() then
		tableView = self.ui.m_tableView
	else
		tableView = self.ui.m_tableViewBuff
	end
	-- 获取数据

	local dataList ,dataList2 = NewHeroListManager:getData(true, entrance, v_tabIndex, tableView:getContentSize().height, false)
	for k, v in ipairs(dataList) do
		local p = 0
		if self.heroPowerControl:isOpenNewHeroView() then
			p = 0 --self.heroPowerControl:getHeroTotalPower(v)
		end
		dataList[k] = {heroid=v, power=p}
	end

	for k, v in ipairs(dataList2) do
		local p = 0
		if self.heroPowerControl:isOpenNewHeroView() then
			p = 0 --self.heroPowerControl:getHeroTotalPower(v)
		end
		dataList2[k] = {heroid=v, power=p}
	end

    local heroBuff = CCCommonUtilsForLua:isFunOpenByKey('hero_buff')
	self.sourceData = {}
	local selfTotalScore = 0	-- 自己的总分
	local heroList = HeroManager:getHeroInfo()
	if self.heroPowerControl:isOpenNewHeroView() and entrance == NewHeroListEntrance.HallOfHero then
		self:sortHeros(dataList, self.m_selectSortType)
		if self.m_selectSortType ~= 1 then --未获取的不需要用战斗力排
			self:sortHeros(dataList2, self.m_selectSortType)
		end
	end

	if CCCommonUtilsForLua:isFunOpenByKey("one_key_load_tag") then
	 	self.ui.menu_node:setVisible(true)
	 	self:getDataNew(dataList,dataList2,heroBuff,selfTotalScore,heroList,tabIndex,tableView)
	else
		self.ui.menu_node:setVisible(false)
		self:getData(dataList,dataList2,heroBuff,selfTotalScore,heroList,tabIndex,tableView)
	end
	
end

function HeroListView:getData(dataList,dataList2,heroBuff,selfTotalScore,heroList,tabIndex,tableView)

	for i=1,#dataList,column do
		local lineArray = {}
		lineArray.type = 0
		lineArray.entrance = entrance
		lineArray.tabIndex = v_tabIndex
		lineArray.clickArea = tableView
		lineArray.parent = self
		lineArray.heroBuff = heroBuff
		lineArray.data = {}
		for j=i,i+column-1 do
			if j <= #dataList then
				table.insert(lineArray.data, dataList[j])

				if entrance == NewHeroListEntrance.HallOfHero then
					if heroList ~= nil then
						local heroInfo = heroList[dataList[j].heroid]
						selfTotalScore = selfTotalScore + HeroBuffManager:getScore(heroInfo.level, heroInfo:getStar())
					end
				end
			end
		end
		table.insert(self.sourceData, lineArray)
		
	end
	
	if #dataList2 > 0 then
		local lineArray = {}
		lineArray.type = 1
		table.insert(self.sourceData, lineArray)
	
		for i=1,#dataList2,column do
			local lineArray = {}
			lineArray.type = 0
			lineArray.entrance = entrance
			lineArray.tabIndex = v_tabIndex
			lineArray.clickArea = tableView
			lineArray.parent = self
			lineArray.data = {}
			for j=i,i+column-1 do
				if j <= #dataList2 then
					table.insert(lineArray.data, dataList2[j])
				end
			end
			table.insert(self.sourceData, lineArray)
			end
		
	end
	-- dump(self.sourceData, "")
	if self.ui.m_tableView:isVisible() then
		self.ui:setTableViewDataSource("m_tableView", self.sourceData)
	else
		self.ui:setTableViewDataSource("m_tableViewBuff", self.sourceData)
	end
	
	self:refreshBuff(#dataList,#dataList2,selfTotalScore, tabIndex)
end

function HeroListView:getDataNew(dataList,dataList2,heroBuff,selfTotalScore,heroList,tabIndex)
	for i=1,#dataList,column do
		local skill_type = CCCommonUtilsForLua:call("getPropByIdGroup","general_base", dataList[i], "skill_type")
		if self.m_skillType[tonumber(skill_type)] == true then
			local lineArray = {}
			lineArray.type = 0
			lineArray.entrance = entrance
			lineArray.tabIndex = v_tabIndex
			lineArray.clickArea = tableView
			lineArray.parent = self
			lineArray.heroBuff = heroBuff
			lineArray.data = {}
			for j=i,i+column-1 do
				if j <= #dataList then
					table.insert(lineArray.data, dataList[j])

					if entrance == NewHeroListEntrance.HallOfHero then
						if heroList ~= nil then
							local heroInfo = heroList[dataList[j].heroid]
							selfTotalScore = selfTotalScore + HeroBuffManager:getScore(heroInfo.level, heroInfo:getStar())
						end
					end
				end
			end
			table.insert(self.sourceData, lineArray)
		end
	end
	
	if #dataList2 > 0 then
		local lineArray = {}
		lineArray.type = 1
		table.insert(self.sourceData, lineArray)
		local skill_type = CCCommonUtilsForLua:call("getPropByIdGroup","general_base", dataList[i], "skill_type")
		if self.m_skillType[tonumber(skill_type)] == true then
			for i=1,#dataList2,column do
				local lineArray = {}
				lineArray.type = 0
				lineArray.entrance = entrance
				lineArray.tabIndex = v_tabIndex
				lineArray.clickArea = tableView
				lineArray.parent = self
				lineArray.data = {}
				for j=i,i+column-1 do
					if j <= #dataList2 then
						table.insert(lineArray.data, dataList2[j])
					end
				end
				table.insert(self.sourceData, lineArray)
			end
		end
	end
	-- dump(self.sourceData, "")
	if self.ui.m_tableView:isVisible() then
		self.ui:setTableViewDataSource("m_tableView", self.sourceData)
	else
		self.ui:setTableViewDataSource("m_tableViewBuff", self.sourceData)
	end
	
	self:refreshBuff(#dataList,#dataList2,selfTotalScore, tabIndex)
end

-- 刷新图鉴信息
function HeroListView:refreshBuff( count1,count2,selfTotalScore, tabIndex )
	if entrance ~= NewHeroListEntrance.HallOfHero then
		return
	end	

	-- 完成度
	local hasHeroCount = count1
	local totalHeroCount = hasHeroCount + count2
	self.ui.m_labelPro:setString(getLang("9200249",hasHeroCount,totalHeroCount))
	if hasHeroCount > 0 then
		self.ui.m_proLeft:setVisible(true)
		self.ui.m_proMain:setVisible(true)
		local process = hasHeroCount / totalHeroCount
		process = math.min(process,1)
		self.ui.m_proMain:setScaleX(process * 32.55)
		self.ui.m_proRight:setVisible(process>=1)
	else
		self.ui.m_proLeft:setVisible(false)
		self.ui.m_proMain:setVisible(false)
		self.ui.m_proRight:setVisible(false)
	end

	if tabIndex ~= 0 then
		return
	end
	-- 
	self.ui.m_nowLvLabel:setString(getLang("103010")) --103010=当前积分:
	-- 下档加成
	local nextBuff = HeroBuffManager:getNextBuff(selfTotalScore)
	local nextScore = 0
	if nextBuff then
		nextScore = tonumber(nextBuff.exp)
	else
		nextScore = HeroBuffManager:getMaxExp()
	end
	self.ui.m_tipsProLabel:setString(selfTotalScore..'/'..nextScore)
	local process = math.min(1, selfTotalScore / nextScore)
	self.ui.m_tipsProSprite:setScaleX(process)

	-- 
	if self.scrollView == nil then
		local scrollView = cc.ScrollView:create()
	    scrollView:setViewSize(self.ui.m_tipsListNode:getContentSize())
	    scrollView:setPosition(cc.p(0,0))
	    scrollView:setScale(1.0)
	    scrollView:ignoreAnchorPointForPosition(true)
	    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	    self.ui.m_tipsListNode:addChild(scrollView)
	    self.scrollView = scrollView
	end

	self.scrollView:getContainer():removeAllChildren()
	local cH = self.ui.m_tipsListNode:getContentSize().height
    local height = 0
    local mainNode = cc.Node:create()

    HeroBuffManager:setCurBuff(selfTotalScore)
    
	if nextBuff then
		local list = string.split(nextBuff.skill_dialog, '|')
		if list then
			for i=1,#list do
				local title = nil
				if i == 1 then
					title = getLang('9200277') -- 9200277=下档加成：
				end

				local content = nil
				local config = string.split(list[i], ';')
				Dprint("HeroListView:refreshBuff", list[i])
				if config and #config>=2 then
					content = getLang(config[1], config[2])
				end

		    	local cell = HeroBuffInfoCell:create(title, content, cc.c3b(147,147,147))

		    	mainNode:addChild(cell)
		    	height = height + 30
		    	cell:setPosition(cc.p(0, 0 - height))
			end
		end
	else
		-- 9200277=下档加成：
		-- 9200287=已达最大值
		local cell = HeroBuffInfoCell:create(getLang('9200277'), getLang('9200287'), cc.c3b(147,147,147))
    	mainNode:addChild(cell)
    	height = height + 30
    	cell:setPosition(cc.p(0, 0 - height))
	end


	-- 当前总加成
	height = height + 10
	local curTotalBuff = HeroBuffManager:getCurTotalBuff(selfTotalScore)
	local index = 1
	for k,v in pairs(curTotalBuff) do
		local title = nil
		if index == 1 then
			title = getLang('9200294') -- 9200294=当前总加成：
			index = index + 1
		end

		local content = getLang(v.id, v.value)
		local cell = HeroBuffInfoCell:create(title, content, cc.c3b(132,233,170))

    	mainNode:addChild(cell)
    	height = height + 30
    	cell:setPosition(cc.p(0, 0 - height))
	end
	-- 当前无踪加成
	if index == 1 then
		local cell = HeroBuffInfoCell:create(getLang('9200294'), getLang('108714'), cc.c3b(132,233,170))	--108714=无
    	mainNode:addChild(cell)
    	height = height + 30
    	cell:setPosition(cc.p(0, 0 - height))
	end

    self.scrollView:addChild(mainNode)
    mainNode:setPosition(cc.p(0, height))
    self.scrollView:setContentSize(CCSize(self.ui.m_tipsListNode:getContentSize().width,height))
    self.scrollView:setContentOffset(CCPoint(0, cH - height))
end

function HeroListView:refreshSelectTag()
	for i = 1, #self.m_skillType, 1 do
		self.ui["m_selectColor"..i]:setVisible(self.m_skillType[i])
	end
end

function HeroListView:onClickSOK(  )
	-- 骑士之剑
	PopupViewController:call("removeAllPopupView")
	
	local sokControl = require('game.swordOfKnight.SwordOfKnightController').getInstance()
	sokControl:openMainView()
end


function HeroListView:onClickBtnTab(pSender, event)
	local tag = pSender:getTag()
	Dprint('HeroListView:onClickBtnTab tag='..tag)

	if tag ~= v_tabIndex then
		self:refreshView(tag)
	end
	
end

function HeroListView:onClickBtnTabNew(pSender, event)
	local tag = pSender:getTag()
	Dprint('HeroListView:onClickBtnTabNew tag='..tag)
	self:closeSortView()
	self:updateTabSelectStatus(tag)
	self:onClickBtnTab(pSender, event)
end

-- 标签选择
function HeroListView:onClickBtnCheck(pSender, event)
	self.ui.m_TabListNode:setVisible(not self.ui.m_TabListNode:isVisible())
end
-- 标签btn
function HeroListView:onClickBtnTag(pSender, event)
	local tag = pSender:getTag()
	Dprint('HeroListView:onClickBtnTag tag='..tag)
	self.m_skillType[tag + 1] = not self.m_skillType[tag + 1]
	self:refreshSelectTag()
	self:refreshView(v_tabIndex)
end

-- 打开英雄官职
function HeroListView:onHeroOfficial(  )
 	local view = Drequire("game.hero.NewHeroGarrison.HeroGarrisonView_new"):create()
	PopupViewController:addPopupInView(view)
end

function HeroListView:onTipsInfoButtonClick()
	Dprint('HeroListView:onTipsInfoButtonClick')
    local view = Drequire("game.hero.NewUI_v2.HeroBuffRewardView"):create(HeroBuffManager:getList())
    PopupViewController:addPopupView(view)
end

function HeroListView:onClickBtnSlot()
	self.ui.m_sprSlotPoint:setVisible(false)
	if self.m_slotKey then
		CCUserDefault:sharedUserDefault():setBoolForKey(self.m_slotKey, false)
		CCUserDefault:sharedUserDefault():flush()
	end

	local dic = CCDictionary:create()
    dic:setObject(CCString:create("BuildMoreInfoView"), "name")
	dic:setObject(CCString:create("1"), "type")
	local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_HALLOFHERO)  --英雄殿堂
	dic:setObject(CCString:create(tostring(buildId)), "buildId")

	local count = self:getHeroObtainCount()
	dic:setObject(CCString:create(tostring(count)), "heroCount")

    LuaController:call("openPopViewInLua", dic)
end

-- 一键释放所有俘虏
function HeroListView:onReleaseAll()
	HeroManager.ReleaseAllHero()
end

function HeroListView:showTipView( show )
	Dprint('HeroListView:showTipView',show)
    if show then 
        self.ui.m_moveNode:setPositionY(0)
    else
        local yOffset = -270
        if CCCommonUtilsForLua:call("checkBeIphoneX") then
            yOffset = -220
        end
        self.ui.m_moveNode:setPositionY(yOffset)
    end
    self.isTipViewShow = show
    self.ui.m_tipsArrSprite:setFlipY(not show)

    if CCCommonUtilsForLua:isFunOpenByKey('hero_buff') then
        local yOffset = 0
        if CCCommonUtilsForLua:call("checkBeIphoneX") then
            yOffset = 50
        end
        local offset = self.ui.m_tableViewBuff:getContentOffset()
        local minPos1 = self.ui.m_tableViewBuff:minContainerOffset()
        local tPoit = cc.p(self.ui.m_contentNode:getPosition())
        local tSize = self.ui.m_contentNode:getContentSize()
        if self.isTipViewShow then
            self.ui.m_tableViewBuff:setPositionY(tPoit.y + 270)
            self.ui.m_tableViewBuff:setViewSize(cc.size(tSize.width, tSize.height - 270))
        else
            self.ui.m_tableViewBuff:setPositionY(tPoit.y + yOffset)
            self.ui.m_tableViewBuff:setViewSize(cc.size(tSize.width, tSize.height - yOffset))
        end
        self.ui.m_tableViewBuff:reloadData()
        local minPos2 = self.ui.m_tableViewBuff:minContainerOffset()
        if offset.y >= 0 then
            offset.y = 0
        else
            offset.y = offset.y + minPos2.y - minPos1.y
        end
        self.ui.m_tableViewBuff:setContentOffset(offset)
    end
end

function HeroListView:onEnter()
	if entrance == NewHeroListEntrance.HallOfHero then
		self.ui.m_titleTxt:setString(getLang("169601"))
	elseif entrance == NewHeroListEntrance.Prison then
		self.ui.m_titleTxt:setString(getLang("102006"))
	elseif entrance == NewHeroListEntrance.Graveyard then
		self.ui.m_titleTxt:setString(getLang("164865"))
	end

	local t = tolua.cast(self, "cc.Node")
	local function onRefresh( ref )
		Dprint("HeroListView:onEnter  onRefresh")
		self:refreshView(v_tabIndex)
		self:updateTabSelectStatus(v_tabIndex)
	end
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_refresh")
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_prisoner_info_refresh")
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "Hero_Info_Refresh_MainList")
	CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_TOOL_CHANGE)
	
	-- 重新设置touchEnabled，解决由当前页面切到二级页面再返回，列表滑动无响应
	if self.ui.m_tableView and self.ui.m_tableView:isVisible() then
		self.ui.m_tableView:setTouchEnabled(false)
		self.ui.m_tableView:setTouchEnabled(true)
	end
	if entrance == NewHeroListEntrance.HallOfHero and CCCommonUtilsForLua:isFunOpenByKey('hero_buff') and self.ui.m_tableViewBuff then
		self.ui.m_tableViewBuff:setTouchEnabled(false)
		self.ui.m_tableViewBuff:setTouchEnabled(true)
	end
	self:updateTabSelectStatus(v_tabIndex)

	-- 更新英雄图鉴加成数据
	if CCCommonUtilsForLua:isFunOpenByKey('hero_buff') then
		HeroBuffManager:getEffectValue()
	end

	if self.heroPowerControl:isOpenNewHeroView() then
		self:updateSortSelectStatus()
	else
		self:refreshView(v_tabIndex)
	end
end

function HeroListView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "Hero_Info_Refresh_MainList")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_refresh")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_prisoner_info_refresh")
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function HeroListView:onTouchBegan(x, y)
	Dprint('HeroListView:onTouchBegan')
    self.tipsBtnTouched = false
	if self.heroPowerControl:isOpenNewHeroView() and self.ui.m_nodeSort:isVisible() and not touchInside(self.ui.m_nodeSortList, x, y) then 
        self:closeSortView()
    end

    if touchInside(self.ui.m_pNodeBotTouchArea, x, y) then 
        self.tipsBtnTouched = true
    	return true
    end
    return false
end

function HeroListView:onTouchMoved(x, y)
end

function HeroListView:onTouchEnded(x, y)
	Dprint('HeroListView:onTouchEnded')
    if self.tipsBtnTouched and touchInside(self.ui.m_pNodeBotTouchArea, x, y) then 
        self.tipsBtnTouched = false
        self.isTipViewShow = not self.isTipViewShow
        self:showTipView(self.isTipViewShow)
        return 
    end
end

-- 获取引导结点
function HeroListView:getGuideNode( key )
	if key == 'LUA_herohall_1' then
		local _cell = nil
		if self.ui.m_tableView:isVisible() then
			_cell = self.ui.m_tableView:cellAtIndex(0)
		else
			_cell = self.ui.m_tableViewBuff:cellAtIndex(0)
		end
		if _cell then
			return _cell:getCellNode(1)
		end
	elseif key == 'AC_back' then
		return UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
	end
end

function HeroListView:onSortClickBtn(pSender, event)
	self.m_isShowSortView = not self.m_isShowSortView
	self.ui.m_nodeSort:setVisible(self.m_isShowSortView)
	self.ui.m_sprArrow:setRotation(self.m_isShowSortView and 0 or 180)
end

function HeroListView:onSortTypeClickBtn(pSender, event)
	self.m_selectSortType = pSender:getTag()
	self:updateSortSelectStatus()
end

function HeroListView:closeSortView()
	self.m_isShowSortView = false
	self.ui.m_nodeSort:setVisible(false)
	self.ui.m_sprArrow:setRotation(180)
end

function HeroListView:updateSortSelectStatus(idx)
	for i = 1, 4 do
        if i == self.m_selectSortType then
            self.ui["m_btnSortType"..i]:setEnabled(false)
			self.ui.m_lblSort:setString(self.m_sortText[i])
			self.ui["m_lblSortType"..i]:setColor(ccc3(251,235,187))
        else
            self.ui["m_btnSortType"..i]:setEnabled(true)
			self.ui["m_lblSortType"..i]:setColor(ccc3(190,192,195))
        end
    end
	self:closeSortView()
	self:refreshView(v_tabIndex)
end

function HeroListView:updateTabSelectStatus(idx)
	for i = 0, 3 do
        if i == idx then
            self.ui["m_btnTab_"..i+1]:setEnabled(false)
        else
            self.ui["m_btnTab_"..i+1]:setEnabled(true)
        end
    end
end

function HeroListView:sortHeros(heroDatas, type)
	if heroDatas == nil then
		return
	end
	if type == 1 then --战力
		table.sort(heroDatas, function (heroData1, heroData2)
			local heroInfo1 = HeroManager.getHeroInfoById(heroData1.heroid)
			local heroInfo2 = HeroManager.getHeroInfoById(heroData2.heroid)
			if heroInfo1 == nil or heroInfo1 == nil then
				return false
			end

			local q1 = tonumber(heroInfo1.color)
			local q2 = tonumber(heroInfo2.color)
			local lv1 = tonumber(heroInfo1.level)
			local lv2 = tonumber(heroInfo2.level)
			local s1 = tonumber(heroInfo1.star)
			local s2 = tonumber(heroInfo2.star)
			local t1 = tonumber((heroInfo1.subtype2 and heroInfo1.subtype2 ~= "") and heroInfo1.subtype2 or 100)
			local t2 = tonumber((heroInfo2.subtype2 and heroInfo2.subtype2 ~= "") and heroInfo2.subtype2 or 100)
			if heroData1.power ~= heroData2.power then
				return heroData1.power>heroData2.power
			elseif lv1 ~= lv2 then
				return lv1>lv2
			elseif q1 ~= q2 then
				return q1>q2
			elseif s1 ~= s2 then
				return s1>s2
			elseif t1 ~= t2 then
				return t1<t2
			else
				return false
			end
		end)
	elseif type == 2 then --品质
		table.sort(heroDatas, function (heroData1, heroData2)
			local heroInfo1 = HeroManager.getHeroInfoById(heroData1.heroid)
			local heroInfo2 = HeroManager.getHeroInfoById(heroData2.heroid)
			if heroInfo1 == nil or heroInfo1 == nil then
				return false
			end

			local q1 = tonumber(heroInfo1.color)
			local q2 = tonumber(heroInfo2.color)
			local lv1 = tonumber(heroInfo1.level)
			local lv2 = tonumber(heroInfo2.level)
			local s1 = tonumber(heroInfo1.star)
			local s2 = tonumber(heroInfo2.star)
			local t1 = tonumber((heroInfo1.subtype2 and heroInfo1.subtype2 ~= "") and heroInfo1.subtype2 or 100)
			local t2 = tonumber((heroInfo2.subtype2 and heroInfo2.subtype2 ~= "") and heroInfo2.subtype2 or 100)
			if q1 ~= q2 then
				return q1>q2
			elseif heroData1.power ~= heroData2.power then
				return heroData1.power>heroData2.power
			elseif lv1 ~= lv2 then
				return lv1>lv2
			elseif s1 ~= s2 then
				return s1>s2
			elseif t1 ~= t2 then
				return t1<t2
			else
				return false
			end
		end)
	elseif type == 3 then --等级
		table.sort(heroDatas, function (heroData1, heroData2)
			local heroInfo1 = HeroManager.getHeroInfoById(heroData1.heroid)
			local heroInfo2 = HeroManager.getHeroInfoById(heroData2.heroid)
			if heroInfo1 == nil or heroInfo1 == nil then
				return false
			end

			local lv1 = tonumber(heroInfo1.level)
			local lv2 = tonumber(heroInfo2.level)
			local q1 = tonumber(heroInfo1.color)
			local q2 = tonumber(heroInfo2.color)
			local s1 = tonumber(heroInfo1.star)
			local s2 = tonumber(heroInfo2.star)
			local t1 = tonumber((heroInfo1.subtype2 and heroInfo1.subtype2 ~= "") and heroInfo1.subtype2 or 100)
			local t2 = tonumber((heroInfo2.subtype2 and heroInfo2.subtype2 ~= "") and heroInfo2.subtype2 or 100)
			if lv1 ~= lv2 then
				return lv1>lv2
			elseif heroData1.power ~= heroData2.power then
				return heroData1.power>heroData2.power
			elseif q1 ~= q2 then
				return q1>q2
			elseif s1 ~= s2 then
				return s1>s2
			elseif t1 ~= t2 then
				return t1<t2
			else
				return false
			end
		end)
	elseif type == 4 then --兵种
		table.sort(heroDatas, function (heroData1, heroData2)
			local heroInfo1 = HeroManager.getHeroInfoById(heroData1.heroid)
			local heroInfo2 = HeroManager.getHeroInfoById(heroData2.heroid)
			if heroInfo1 == nil or heroInfo1 == nil then
				return false
			end

			local q1 = tonumber(heroInfo1.color)
			local q2 = tonumber(heroInfo2.color)
			local lv1 = tonumber(heroInfo1.level)
			local lv2 = tonumber(heroInfo2.level)
			local s1 = tonumber(heroInfo1.star)
			local s2 = tonumber(heroInfo2.star)
			local t1 = tonumber((heroInfo1.subtype2 and heroInfo1.subtype2 ~= "") and heroInfo1.subtype2 or 100)
			local t2 = tonumber((heroInfo2.subtype2 and heroInfo2.subtype2 ~= "") and heroInfo2.subtype2 or 100)
			if t1 ~= t2 then
				return t1<t2
			elseif heroData1.power ~= heroData2.power then
				return heroData1.power>heroData2.power
			elseif lv1 ~= lv2 then
				return lv1>lv2
			elseif q1 ~= q2 then
				return q1>q2
			elseif s1 ~= s2 then
				return s1>s2
			else
				return false
			end
		end)
	end
end
return HeroListView