
local SBFBattleRankCell = class("KnightBigCell",
	function()
		return cc.Layer:create() 
	end
)
SBFBattleRankCell.__index = SBFBattleRankCell
local SBFBattleRankView = class("SBFBattleRankView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local ITEM_COUNT = 4	-- 阵营数量
local ROUND_MAX = 10	-- 轮次最大值
local CAMP_RANK = 1		-- 阵营排行
local PERSON_RANK = 2	-- 个人排行
function SBFBattleRankView:ctor(params)
    --local viewSize = params.viewSize
	CCLoadSprite:call("loadDynamicResourceByName", "NewWorldBg_face")
	CCLoadSprite:call("loadDynamicResourceByName", "SeaWar1_face")
    utils.getExtendClass( "Template_ui" ):create(self,"SBFBattleRankView.ccbi",0,nil,true,{
		'onClickClose','onReturnButtonClick','onTabClick','onRankClick','onHelpClick'
	})
	self:initView(params)
end

function SBFBattleRankView:initView(params)
    self.m_rankData = {}
	self.m_data = {} -- 跟人排行全部数据
    self.m_campCtrl = SBFCampCtrl.getInstance()
	self.m_groupId = tonumber(self.m_campCtrl.m_loop) -- 默认轮次位0
	self.m_campIdx = 0  -- 0 全部 1-4代表四个阵营
	self.m_select = CAMP_RANK -- 当前页签
	self.ui.m_campName:setString(getLang("52661092"))
	self.ui.m_point:setString(getLang("133114"))
	self.ui.m_award:setString(getLang("52661096"))
	self.ui.m_roundsLab:setString("阵营轮次")
	-- local name = {"","A","B","C","D"}
	-- for i = 1, ITEM_COUNT + 1, 1 do
	-- 	CCCommonUtilsForLua:setButtonTitle(self.ui["m_rankBtn"..i],i == 1 and getLang("52661101") or getLang("52661092")..name[i])
	-- end
	CCCommonUtilsForLua:setButtonTitle(self.ui["m_rankBtn1"], getLang("52661101"))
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

	self.m_titleY = self.ui.m_titleNode:getPositionY()
	
	
	self:resetCampData(params)
	return true
end
-- 初始化轮组 组建
function SBFBattleRankView:initGroupView()
	local params = {}
    params.arr = {}
	local choseIndex = 0
	for index = 1 ,tonumber(self.m_campCtrl.m_loop) do 
        local value = {}
        value.valueKey = index 
        value.valueString = index.."/"..self.m_campCtrl.m_maxLoop
        params.arr[#params.arr + 1] =  value
        if self.m_groupId == index then 
            choseIndex = index
        end 
    end

    params.choseIndex =  choseIndex
    --self.m_groupId = selfm_groupId
    params.changeEventKey = "history_rank_update"
	if self.m_roundView == nil then
		self.m_roundView = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFRankWarzoneNode"):create(params)
		self.ui.m_roundsNode:addChild(self.m_roundView)
	
		self.m_roundView:setChangeSelectFunc(function(config)
			  self.m_groupId = config.valueKey
			  self:updateRankLayer()
		 end )
	end
	self.ui.m_roundsLab:setVisible(true)
end

function SBFBattleRankView:updateRankLayer()
	if self.m_select == 1 then
		self.m_campCtrl:reqRankData(self.m_groupId)
	else
		self.m_campCtrl:reqPersonData(self.m_groupId)
	end
end

function SBFBattleRankView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	self:setTitleName(getLang("52661087"))
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang("52661087"))
    registerScriptObserver(self, self.refreshView, "ANGEL_CAMP_INFO_BACK")
	registerScriptObserver(self, self.refreshCampData, "skyFightHandler.battleFieldRank")
	registerScriptObserver(self, self.refreshPerData, "skyFightHandler.personalRank")
end

function SBFBattleRankView:onExit()
    --gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "ANGEL_CAMP_INFO_BACK")
	unregisterScriptObserver(self, "skyFightHandler.battleFieldRank")
	unregisterScriptObserver(self, "skyFightHandler.personalRank")
end

function SBFBattleRankView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
-- refreshView -- 刷新视图
function SBFBattleRankView:refreshView()
	if self.m_groupId >= 1 then
		self:initGroupView()
	end
    self.ui.m_areaLab:setString(getLang("52661080",self.m_data.area))
	if self.m_select == CAMP_RANK then
		self.ui.m_award:setVisible(false)
		self.ui.m_rankBntNode:setVisible(false)
		self.ui.m_titleNode:setPositionY(self.ui.m_rankBntNode:getPositionY())
		self.ui.m_desLab:setString("恭喜XX阵营晋级成功")
		self.m_rankData = self.m_data.campRank
		local campName = SBFCampCtrl.getInstance():getCampName(self.m_data.campRank[1],self.m_data.campRank[1].angleType)
		if self.m_campCtrl.m_subFSM == SkyStageType.SKY_RESULT  then
			if tonumber(self.m_data.area) > 1 then 
				self.ui.m_desLab:setString(getLang("52661091",campName))
			else
				self.ui.m_desLab:setString(getLang("52661351",campName))
			end
		else
			self.ui.m_desLab:setString(getLang("52661097"))
		end
		self.ui.m_campName:setString(getLang("52661092"))
	else
		if self.m_data.campList then
			for key, v in pairs(self.m_data.campList) do
				local side = tonumber(v.side)
				if tonumber(v.campId) == self.m_campCtrl.m_cId then
					CCCommonUtilsForLua:setButtonTitle(self.ui["m_rankBtn"..side+1],getLang("52661046"))
				else
					local campName = SBFCampCtrl.getInstance():getCampName(v,v.angleType)
					CCCommonUtilsForLua:setButtonTitle(self.ui["m_rankBtn"..side+1],campName)
				end
			end
		end
		
		self.ui.m_award:setVisible(true)
		self.ui.m_rankBntNode:setVisible(true)
		self.ui.m_titleNode:setPositionY(self.m_titleY)
		local rank =  self.m_data.myRank
		if tonumber(self.m_data.myRank) == 0 and self.m_groupId >= tonumber(self.m_campCtrl.m_loop) then
			rank = self.m_campCtrl.m_subFSM < SkyStageType.SKY_WAR and getLang("52661104") or getLang("169098")
		elseif tonumber(self.m_data.myRank) == 0 then
			rank = getLang("169098")
		end
		self.ui.m_desLab:setString(getLang("170902")..rank)
		self.ui.m_campName:setString(getLang("52661095"))
		-- 全部阵营的
		if self.m_campIdx == 0 then
			self.m_rankData = self.m_data.rankData
		else
			self.m_rankData = {}
			-- 展示当前阵营的
			for key, v in pairs(self.m_data.rankData) do
				if tonumber(v.side)  == self.m_campIdx then
					table.insert(self.m_rankData,v)
				end
			end
		end
		for i = 1, 5, 1 do
			self.ui["m_rankBtn"..i]:setEnabled(i ~= self.m_campIdx+1)
		end
	end

	self.ui.m_emptTips:setString("")
	if #self.m_rankData == 0 then
		self.ui.m_emptTips:setString(getLang("52661302"))
	end
end

-- initTableView -- 初始化tableview
function SBFBattleRankView:initTableView()
    self.ui.m_listNode:removeAllChildren()
	self.m_tableView = nil

	self.ui.m_listNode:setPositionY(self.ui.m_titleNode:getPositionY() - 60)
	self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,self.ui.m_listNode:getPositionY()))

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

function SBFBattleRankView:cellSizeForTable(table, idx)
	if (idx >= #self.m_rankData) then return 0, 0 end	
	return 640, 88	
end

function SBFBattleRankView:tableCellAtIndex(table, idx)
	if (idx >= #self.m_rankData) then return end
	local cell = table:dequeueCell()
	if (cell) then
		local node = cell:getChildByTag(666)
		if node then 
			node:refreshCell(self.m_rankData[idx+1],idx,self.m_select,self.m_data.myRank,self.m_groupId)
		end
	else
		cell = cc.TableViewCell:create()
		local node = SBFBattleRankCell:create()
        if node then
            node:refreshCell(self.m_rankData[idx+1],idx,self.m_select,self.m_data.myRank,self.m_groupId)
            node:setTag(666)
		    cell:addChild(node)
        end
	end
	return cell
end

function SBFBattleRankView:numberOfCellsInTableView(table)
	return #self.m_rankData  or 0
end

function SBFBattleRankView:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end

function SBFBattleRankView:onHelpClick(pSender, event)
	--FaqHelper:call("showSingleFAQ", "45337")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang("52661412"),{textColor=cc.c3b(184,172,132),ccb="SBFSkyBattleStageIllustrateNew.ccb"})
    PopupViewController:addPopupView(view)
end

-- 页签事件
function SBFBattleRankView:onRankClick(pSender, event)
	local tag = pSender:getTag()
	if tag == self.m_campIdx then
		return
	end
	self.m_campIdx = tag
	self:refreshView()
	self.m_tableView:reloadData()
end
-- 页签事件
function SBFBattleRankView:onTabClick(pSender, event)
    local tag = pSender:getTag()
	if tag == self.m_select then
		return
	end
	
	if tag == 1 then
		self.m_campCtrl:reqRankData(self.m_groupId)
	else
		self.m_campCtrl:reqPersonData(self.m_groupId)
	end
	for i = 1, 2, 1 do
		self.ui["m_tabBtn"..i]:setEnabled(i ~= tag)
	end
end

function SBFBattleRankView:resetCampData(tbl)
	self.m_rankData = {}
	self.m_data = tbl
  
	self.m_data.campRank = tbl.rank
	--self.m_groupId = tonumber(tbl.curRound)
    self.m_select = 1
	self:refreshView()
	self:initTableView()
end

function SBFBattleRankView:refreshCampData(ref)
	local tbl = dictToLuaTable(ref)
	self:resetCampData(tbl)
end

function SBFBattleRankView:refreshPerData(ref)
	local tbl = dictToLuaTable(ref)
	self.m_rankData = {}
	self.m_data = tbl
    local campRank = {}
	self.m_select = 2
    --self.m_data.rankData = campRank
   -- self.m_groupId = 0 --tonumber(tbl.curRound+1)
	self:refreshView()
	self:initTableView()
	
end

------------------------SBFBattleRankCell-----------------------------
function SBFBattleRankCell:create()
	local node = SBFBattleRankCell.new()
	if (node:initNode()) then
		return node
	end
end
function SBFBattleRankCell:initNode()
	local ccbUri = "SBFBattleRankCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:addChild(node)
   
    return true
end

function SBFBattleRankCell:refreshCell(data, idx,type,myRank,groupId)
	local camp_flag = {"tiankongzhanchang47","tiankongzhanchang48","tiankongzhanchang49","tiankongzhanchang46"}
   self.m_bg:setSpriteFrame(CCLoadSprite:call("loadResource", camp_flag[tonumber(data.side)]..".png"))
   self.m_bg:setContentSize(cc.size(640,82))
   self.m_head:setVisible(false)
   self.m_rewardBtn:setVisible(false)
   self.myRank = tonumber(myRank)
   self.m_idx = idx + 1
   self:initReward()
   if type == PERSON_RANK then
		self.m_head:setVisible(true)
		local right = tonumber(self.m_rewardIdTab[#self.m_rewardIdTab].right)
		local show = right >= (idx + 1) and true or false
		--self.m_rewardBtn:setVisible(show)
		self.m_rewardBtn:setVisible(tonumber(self.m_rewardIdTab[#self.m_rewardIdTab].right) >= tonumber(data.rank))

		--self.m_head:setSpriteFrame(CCLoadSprite:call("loadResource", camp_flag[idx]))
   end
   self.m_rank:setString(data.rank)

   self.m_point:setString(CC_CMDITOA(data.score))
   local subFSM =  SBFCampCtrl.getInstance().m_subFSM
   if subFSM >= SkyStageType.SKY_RESET and subFSM < SkyStageType.SKY_WAR  and tonumber(data.score) == 0 and groupId == tonumber(SBFCampCtrl.getInstance().m_loop) then
		self.m_point:setString(getLang("52661302"))
   end
   if type == 1 then
		local campName = SBFCampCtrl.getInstance():getCampName(data,data.angleType)
		self.m_name:setString(campName)
   else
		self.m_name:setString(data.name)
   end
   
end
-- 积分
function SBFBattleRankCell:onAwardClick()
	--local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleScoreDetail"):create()
    --PopupViewController:addPopupView(view)
	self:getRewardDataAndOpenView()
end

-- 获取奖励数据并打开奖励界面
function SBFBattleRankCell:getRewardDataAndOpenView()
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

function SBFBattleRankCell:showRewardView(rewardTab, index, titleName, tipsDes)
	local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFRewardView"):create(rewardTab, index, titleName, tipsDes)
	PopupViewController:call("addPopupView", view)
end
-- 解析奖励
function SBFBattleRankCell:initReward()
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
return SBFBattleRankView