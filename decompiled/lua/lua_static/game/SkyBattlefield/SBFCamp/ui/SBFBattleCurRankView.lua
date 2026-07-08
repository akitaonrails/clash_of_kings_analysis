
local SBFBattleCurRankCell = class("KnightBigCell",
	function()
		return cc.Layer:create() 
	end
)
local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

SBFBattleCurRankCell.__index = SBFBattleCurRankCell
local SBFBattleCurRankView = class("SBFBattleCurRankView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local ITEM_COUNT = 4	-- 阵营数量
local CAMP_RANK = 1		-- 阵营排行
local PERSON_RANK = 2	-- 个人排行
function SBFBattleCurRankView:ctor(params)
    --local viewSize = params.viewSize
	CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
	CCLoadSprite:call("loadDynamicResourceByName", "NewWorldBg_face")
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
    utils.getExtendClass( "Template_ui" ):create(self,"SBFBattleCurRankView.ccbi",0,nil,true,{
		'onClickClose','onReturnButtonClick','onTabClick','onRankClick','onDetailClick','onHelpClick'
	})
	self:initView()
end

function SBFBattleCurRankView:initView()
	self.m_campCtrl = SBFCampCtrl.getInstance()
	self.m_rankData = {}
    self.m_data = {}
	self.m_allData = {} -- 跟人排行全部数据
	self.m_select = 1
	self.m_groupId = self.m_campCtrl.m_loop  -- 默认轮次位0
	self.m_campIdx = 0  -- 0 全部 1-4代表四个阵营
    self:initTableView()
 
	self.ui.m_campName:setString(getLang("52661092"))
	self.ui.m_point:setString(getLang("133114"))
	self.ui.m_award:setString(getLang("52661096"))
	self.ui.m_eventTitle:setString(getLang("52661098"))
	-- local name = {"","A","B","C","D"}
	-- for i = 1, ITEM_COUNT + 1, 1 do
	 	CCCommonUtilsForLua:setButtonTitle(self.ui["m_rankBtn1"], getLang("52661101"))
	-- end
	for key, v in pairs(self.m_campCtrl.m_allCampData) do
		local side = tonumber(v.side)
		if tonumber(v.cId) == self.m_campCtrl.m_cId then
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_rankBtn"..side+1],getLang("52661046"))
		else
			local campName = SBFCampCtrl.getInstance():getCampName(v,v.angelType)
			CCCommonUtilsForLua:setButtonTitle(self.ui["m_rankBtn"..side+1],campName)
        end
	end
	local name = {getLang("52661088"),getLang("52661089")}
	for i = 1, 2, 1 do
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_tabBtn"..i], name[i])  
		self.ui["m_tabBtn"..i]:setEnabled(i ~= self.m_select)
	end
	self.m_select = CAMP_RANK
	self.m_titleY = self.ui.m_titleNode:getPositionY()
	self.m_campCtrl:reqRankData(self.m_groupId)

	self.ui.m_eventBg:setContentSize(cc.size(self.ui.m_eventBg:getContentSize().width,self.ui.m_eventNode:getPositionY() - 52))
	self.ui.m_eventListNode:setContentSize(self.ui.m_eventBg:getContentSize())

	self.ui.m_eventListNode:removeAllChildren()
    self.m_scrollView = cc.ScrollView:create()
    self.viewSize = self.ui.m_eventListNode:getContentSize()
    self.m_scrollView:setViewSize(self.viewSize)
	self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setClippingToBounds(true)
    self.m_scrollView:setBounceable(true)
    self.ui.m_eventListNode:addChild(self.m_scrollView) 
	return true
end

function SBFBattleCurRankView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self:setTitleName(getLang("52661087"))
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang("52661087"))
    registerScriptObserver(self, self.refreshCampData, "skyFightHandler.battleFieldRank")
	registerScriptObserver(self, self.refreshPerData, "skyFightHandler.personalRank")
end

function SBFBattleCurRankView:onExit()
    --gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "skyFightHandler.battleFieldRank")
	unregisterScriptObserver(self, "skyFightHandler.personalRank")
end

function SBFBattleCurRankView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
-- refreshView -- 刷新视图
function SBFBattleCurRankView:refreshView()
	--self.ui.m_awardTitle:setVisible(self.m_select ~= 1)
	--self.ui.m_rankTitle:setVisible(self.m_select == 1)
    self.ui.m_areaLab:setString(getLang("52661080",self.m_data.area))
	if self.m_select == CAMP_RANK then
		self.ui.m_scoreBtn:setVisible(false)
		self.ui.m_eventNode:setVisible(true)
		self.ui.m_award:setVisible(false)
		self.ui.m_rankBntNode:setVisible(false)
		self.ui.m_titleNode:setPositionY(self.ui.m_rankBntNode:getPositionY())
		if self.m_campCtrl.m_subFSM == SkyStageType.SKY_RESULT then 
			local campName = SBFCampCtrl.getInstance():getCampName(self.m_data.campRank[1],self.m_data.campRank[1].angelType)
			self.ui.m_desLab:setString(campName)
		else
			self.ui.m_desLab:setString(getLang("52661097"))
		end
		
		self.ui.m_myPoint:setString("")
		self.m_rankData = self.m_data.campRank
		self:eventData()
		self.ui.m_campName:setString(getLang("52661092"))
	else
		self.ui.m_scoreBtn:setVisible(true)
		self.ui.m_eventNode:setVisible(false)
		self.ui.m_award:setVisible(true)
		self.ui.m_rankBntNode:setVisible(true)
		self.ui.m_titleNode:setPositionY(self.m_titleY)
		self.ui.m_desLab:setString("")
		--self.ui.m_myPoint:setString(getLang("52661094").. CC_CMDITOA(self.m_data.myPoint))
		self.ui.m_campName:setString(getLang("52661095"))
		if tonumber(self.m_data.myRank) == 0 then
			self.ui.m_desLab:setString(getLang("663520"))
		elseif tonumber(self.m_data.myRank) > 0 then
			self.ui.m_desLab:setString(getLang("150310",self.m_data.myRank))
		end
		if self.m_campCtrl.m_subFSM == SkyStageType.SKY_WAR then
			self.ui.m_areaLab:setString(self.ui.m_desLab:getString())
			self.ui.m_desLab:setString(getLang("52661094")..CC_CMDITOA(self.m_data.myPoint))
		end

		-- 全部阵营的
		if self.m_campIdx == 0 then
			self.m_rankData = self.m_data.rankData
		else
			self.m_rankData = {}
			-- 展示当前阵营的
			for key, v in pairs(self.m_data.rankData) do
				if tonumber(v.side) == self.m_campIdx then
					table.insert(self.m_rankData,v)
				end
			end
		end
		for i = 1, 5, 1 do
			self.ui["m_rankBtn"..i]:setEnabled(i ~= self.m_campIdx+1)
		end
		
	end
end
-- 切换页签
function SBFBattleCurRankView:refreshTabData()
	if self.m_select == CAMP_RANK then
		self.ui.m_eventNode:setVisible(true)
	else
		self.ui.m_eventNode:setVisible(false)
	end
	self:initTableView()
end
-- 大事件
function SBFBattleCurRankView:eventData()
	self.m_scrollView:getContainer():removeAllChildren()
	local size = self.ui.m_eventListNode:getContentSize()
	if table.isNilOrEmpty(self.m_data.bigEvent) then
		return 
	end
    local height = 0 --#self.m_data.bigEvent * 40
	local y = height
	for i = #self.m_data.bigEvent, 1, -1 do
		local big_data = self.m_data.bigEvent[i]
		y = y + self:createBigLabel(big_data ,y)
		
	end
    self.m_scrollView:setContentSize(CCSize(size.width,y ))
    self.m_scrollView:setContentOffset(cc.p(0, size.height - y ))
end

function SBFBattleCurRankView:createBigLabel(data,sizeHeight)
	local height = 0
	local campName = ""
	local toCampName = ""
	if data.campData then
		campName = SBFCampCtrl.getInstance():getCampName(data.campData,data.campData.angleType)
	end
	if data.toCampData then
		toCampName = SBFCampCtrl.getInstance():getCampName(data.toCampData,data.toCampData.angleType)
	end

	local time = os.date("!%H:%M:%S",tonumber(data.createTime)/1000).."  "..getLang(data.dialog,campName,toCampName,data.eventParam)
	local label = cc.Label:create()
	label:setString(time)
    label:setAnchorPoint(cc.p(0, 1))
    label:setSystemFontSize(18)
	label:setPosition(30,sizeHeight)
  
    label:setDimensions(550, 0)
	self.m_scrollView:addChild(label)

	--1、敌方占领我方的事件，应该是红色字体
	--2、我方占领其他阵营建筑，应该是绿色字体
	--3、与我方无关的事件，应该是白色字	
	if tonumber(data.campId) == self.m_campCtrl.m_cId then
		label:setColor(cc.c3b(66,192,60))
	elseif tonumber(data.toCampID) == self.m_campCtrl.m_cId then
		label:setColor(cc.c3b(167,39,33))
	else
		label:setColor(cc.c3b(191,191,191))
	end
	if label then
		height = label:getContentSize().height
	end
	return height + 11
end

function SBFBattleCurRankView:getCampById(data,campId)

	local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(tonumber(type)+1))
	if not angleInfo  then
		return ""
	end
	local campName = data.name == "" and data.campCoding or data.name
	
	campName = getLang(angleInfo.name).."-"..campName.."#"..tostring(tonumber(campId) + 1)
	return campName

end

-- initTableView -- 初始化tableview
function SBFBattleCurRankView:initTableView()
    self.ui.m_listNode:removeAllChildren()
	self.m_tableView = nil

	self.ui.m_listNode:setPositionY(self.ui.m_titleNode:getPositionY() - 30)
	local height = self.m_select == 1 and self.ui.m_listNode:getPositionY() - self.ui.m_eventNode:getPositionY() or self.ui.m_listNode:getPositionY()
	self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,height))

    self.viewSize = self.ui.m_listNode:getContentSize()
    self.m_tableView = cc.TableView:create(self.viewSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listNode:addChild(self.m_tableView)
	self.m_tableView:reloadData()
end

function SBFBattleCurRankView:cellSizeForTable(table, idx)
	if (idx >= #self.m_rankData) then return 0, 0 end	
	return 640, 88	
end

function SBFBattleCurRankView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_rankData) then return end
	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then 
			node:refreshCell(self.m_rankData[idx+1],idx,self.m_select,self.m_data.myRank)
		end
	else
		cell = cc.TableViewCell:create()
		local node = SBFBattleCurRankCell:create()
        if node then
            node:refreshCell(self.m_rankData[idx+1],idx,self.m_select,self.m_data.myRank)
            node:setTag(666)
		    cell:addChild(node)
        end
	end
	return cell
end

function SBFBattleCurRankView:numberOfCellsInTableView(table)
	return #self.m_rankData  or 0
end

function SBFBattleCurRankView:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end
-- 页签事件
function SBFBattleCurRankView:onRankClick(pSender, event)
	local tag = pSender:getTag() 
	if tag == self.m_campIdx then
		return
	end
	self.m_campIdx = tag
	self:refreshView()
	self.m_tableView:reloadData()
end
-- 页签事件
function SBFBattleCurRankView:onTabClick(pSender, event)
    local tag = pSender:getTag()
	if tag == self.m_select then
		return
	end
	self.m_select = tag
	if tag == 1 then
		self.m_campCtrl:reqRankData(self.m_groupId)
	else
		self.m_campCtrl:reqPersonData(self.m_groupId)
	end
	for i = 1, 2, 1 do
		self.ui["m_tabBtn"..i]:setEnabled(i ~= tag)
	end
end
-- 积分详情
function SBFBattleCurRankView:onDetailClick(pSender, event)
	local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFPersonScoreDetail"):create()
    PopupViewController:addPopupView(view)
end

function SBFBattleCurRankView:onHelpClick(pSender, event)
	--FaqHelper:call("showSingleFAQ", "45337")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang("52661412"),{textColor=cc.c3b(184,172,132),ccb="SBFSkyBattleStageIllustrateNew.ccb"})
    PopupViewController:addPopupView(view)
end

function SBFBattleCurRankView:refreshCampData(ref)
	local tbl = dictToLuaTable(ref)
	self.m_rankData = {}
	self.m_data = tbl
  
	self.m_data.campRank = tbl.rank
	--self.m_groupId = tonumber(tbl.curRound)
    
	self:refreshView()
	self:initTableView()
end

function SBFBattleCurRankView:refreshPerData(ref)
	local tbl = dictToLuaTable(ref)
	self.m_rankData = {}
	self.m_data = tbl
    local campRank = {}

    --self.m_data.rankData = campRank
   -- self.m_groupId = 0 --tonumber(tbl.curRound+1)
	self:refreshView()
	self:initTableView()
end

function SBFBattleCurRankView:initReward()
local reward = CCCommonUtilsForLua:call("getPropByIdGroup", xmlName, equipRewardId, "reward")
		local rwdTab = string.split(reward, "|")
		for i = 1, #rwdTab do
			local rwdItem = string.split(rwdTab[i], ";")
			if #rwdItem >= 2 then
				local rwdIdx = string.split(rwdItem[1], "-")
				if #rwdIdx >= 2 then
					self.m_rewardIdTab[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[2]), rewardId = rwdItem[2]}
				elseif #rwdIdx >= 1 then
					self.m_rewardIdTab[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[1]), rewardId = rwdItem[2]}
				end
			end
		end
end

------------------------SBFBattleCurRankCell-----------------------------
function SBFBattleCurRankCell:create()
	local node = SBFBattleCurRankCell.new()
	if (node:initNode()) then
		return node
	end
end
function SBFBattleCurRankCell:initNode()
	local ccbUri = "SBFBattleCurRankCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
    self.m_campCtrl = SBFCampCtrl.getInstance()
    return true
end

function SBFBattleCurRankCell:refreshCell(data, idx,type,myRank)
   local camp_flag = {"tiankongzhanchang47","tiankongzhanchang48","tiankongzhanchang49","tiankongzhanchang46"}
   self.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", camp_flag[tonumber(data.side)]..".png"))
   self.m_bg:setContentSize(cc.size(640,82))
   self.m_head:setVisible(false)
   self.m_pointBtn:setVisible(false)
   self.m_rewardBtn:setVisible(false)
   
   self.m_data = data
   self.myRank = tonumber(myRank)
   self.m_idx = idx + 1
   self.m_rank:setString(data.rank)
   if data.otherScore and data.otherScore ~= "0" then
		self.m_point:setString(CC_CMDITOA(data.score).."+"..CC_CMDITOA(data.otherScore))
   else
		self.m_point:setString(CC_CMDITOA(data.score))
   end
   self:initReward()
   if type == CAMP_RANK then
		local campName = SBFCampCtrl.getInstance():getCampName(data,data.angleType)
		self.m_pointBtn:setVisible(self.m_campCtrl.m_campIdx == data.campId)
		self.m_pointBtn:setVisible(true)
		self.m_name:setString(campName)
   else
		self.m_head:setVisible(true)
		self.m_rewardBtn:setVisible(tonumber(self.m_rewardIdTab[#self.m_rewardIdTab].right) >= tonumber(data.rank))
		self.m_name:setString(data.name)
		self.m_head:setSpriteFrame(CCLoadSprite:call("loadResource", data.uinfo.pic..".png"))
		self.m_head:setScale(0.3)
   end
   
end
-- 积分
function SBFBattleCurRankCell:onPointClick()
	local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleScoreDetail"):create(self.m_data)
    PopupViewController:addPopupView(view)
end
-- 积分
function SBFBattleCurRankCell:onAwardClick()
	--local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleScoreDetail"):create()
    --PopupViewController:addPopupView(view)
	self:getRewardDataAndOpenView()
end

-- 获取奖励数据并打开奖励界面
function SBFBattleCurRankCell:getRewardDataAndOpenView()
	local myRank = self.myRank or 0
	local idx = self.m_idx or 1
	local found = false
	local index = 0
	local rewardTab = {}
	if myRank > 0 then
		for i = 1, #(self.m_rewardIdTab or {}) do
			local left = self.m_rewardIdTab[i].left
			local right = self.m_rewardIdTab[i].right
			if left <= myRank and myRank <= right then
				if idx == myRank then
					found = true
					index = #rewardTab
				end

				local titleStr = getLang("221120") .. " (" .. getLang("170008") .. ": " .. myRank .. ")"
				rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
				local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
				local rwdData = arrayToLuaTable(rwd)
				for _, v in pairs(rwdData) do
					rewardTab[#rewardTab + 1] = v
				end
				break
			end
		end	
	end
	if #rewardTab == 0 then
		local _rank = myRank == 0 and getLang("169098") or myRank
		local titleStr = getLang("221120") .. " (" .. getLang("170008") .. ": " .. _rank .. ")"
		rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
		rewardTab[#rewardTab + 1] = {type = 1001 ,des = getLang("52661401")}
	end
	if myRank > 0 and myRank < tonumber(self.m_rewardIdTab[#self.m_rewardIdTab].right) then
		idx = myRank
	end
	for i = 1, #(self.m_rewardIdTab or {}) do
		local left = self.m_rewardIdTab[i].left
		local right = self.m_rewardIdTab[i].right
		if not found then
			if left <= idx and idx <= right then
				found = true
				index = #rewardTab
			end
		end

		local titleStr = ""
		if left ~= right then
			titleStr = getLang("221119", tostring(left), tostring(right))
		else
			titleStr = getLang("221121", tostring(left))
		end
		rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
		local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
		local rwdData = arrayToLuaTable(rwd)
		for _, v in pairs(rwdData) do
			rewardTab[#rewardTab + 1] = v
		end
	end
	
	local titleName = getLang("52661077")
	local tipsDes = getLang("52661076")
	self:showRewardView(rewardTab, index, titleName, tipsDes)
end

function SBFBattleCurRankCell:showRewardView(rewardTab, index, titleName, tipsDes)
	local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFRewardView"):create(rewardTab, index, titleName, tipsDes)
	PopupViewController:call("addPopupView", view)
end
-- 解析奖励
function SBFBattleCurRankCell:initReward()
	if not self.m_rewardIdTab then
		self.m_rewardIdTab = {}
		local rewardArr = {}
		local reward = SBFCampCtrl.getInstance():getSkyPersonalRankReward()
		local index = 1
		for key, v in pairs(reward) do
			--local rwdTab = string.split(reward, "|")
			--for i = 1, #rwdTab do
				--local rwdItem = string.split(v, ";")
				--if #rwdItem >= 2 then
					local rwdIdx = string.split(v.rank, "-")
					if #rwdIdx >= 2 then
						self.m_rewardIdTab[index] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[2]), rewardId = v.reward}
					elseif #rwdIdx >= 1 then
						self.m_rewardIdTab[index] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[1]), rewardId = v.reward}
					end
					index = index + 1
					table.insert(rewardArr,v.reward)
				--end
			--end
		end
		table.sort(self.m_rewardIdTab, function ( data1, data2 )
            return tonumber(data1.left) < tonumber(data2.left)
        end)
		if #rewardArr > 0 then
			GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
		end
	end
	
end

return SBFBattleCurRankView