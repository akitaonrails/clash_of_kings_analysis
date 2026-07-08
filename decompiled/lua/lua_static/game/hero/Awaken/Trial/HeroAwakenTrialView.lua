-- 英雄觉醒试炼主界面
local HeroAwakenTrialView = class("HeroAwakenTrialView",
	function()
		return PopupBaseView:create()
	end
)
HeroAwakenTrialView.__index = HeroAwakenTrialView


local viewBtnHeroIds = {
    ["53500"] = true,
    ["53512"] = true
}

function HeroAwakenTrialView:create()
	CCLoadSprite:call("doResourceByCommonIndex", 509, true)
	local view = HeroAwakenTrialView.new()
	Drequire("game.hero.Awaken.Trial.HeroAwakenTrialView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function HeroAwakenTrialView:initView()
	self.hatCtrl = require("game.hero.Awaken.Trial.HeroAwakenTrialController").getInstance()
	self.offset = {}
	self.hatCtrl:reqInfo()
	return true
end

function HeroAwakenTrialView:updateView()
	self.params = self.hatCtrl.trialInfo
	if not table.isNilOrEmpty(self.params) then
		self.canChoose = atoi(self.params.startTime) <=0 --未开始试炼可以选择
		self.generalId = self.params.generalId
		self.monsterType = atoi(self.params.monsterType)
		if self.canChoose and string.isNilOrEmpty(self.params.noReceiveReward) then
			self.params.progress = -1
		end
		self.progress = atoi(self.params.progress) + 1-- 即将要进行的进度
		self.difficulty = atoi(self.params.difficulty)
		self.hatCtrl.generalAwakeChallengeNum = atoi(self.params.challengeNum)
		self.finishListAndLimit = self.params.finishListAndLimit
		self:getFinishAndLimitTbl()
		self:getNoReceiveIndexTbl()
		self:getGeneralList()
		self:setHeadView()
		self:setArmyTypeTable()
		self:setBottomView()
		self:showGetRewardView()
	end
end

-- 取试炼英雄列表
function HeroAwakenTrialView:getFinishAndLimitTbl()
	if CCCommonUtilsForLua:isFunOpenByKey("hero_challenge_siege_sweep") then
		self.ui.m_nodeAttackAll:setVisible(true)
		self.ui.m_lblHardDes:setVisible(true)
	end

	self.finishAndLimitTbl = {}
	if not string.isNilOrEmpty(self.finishListAndLimit) then
		local tblTmp1 = string.split(self.finishListAndLimit, "|") 
		for k, v in ipairs(tblTmp1) do
			local tblTmp2 = string.split(v, ",") 
			local oneData = {
				fin = atoi(tblTmp2[1]),
				need = atoi(tblTmp2[2])
			}
			table.insert(self.finishAndLimitTbl, oneData)
		end
	end
end

function HeroAwakenTrialView:setPassTime()
	self.needTime = -1
	if not table.isNilOrEmpty(self.finishAndLimitTbl) 
	and self.finishAndLimitTbl[self.difficulty + 1] then
		local data = self.finishAndLimitTbl[self.difficulty + 1]
		self.ui.m_lblHardDes:setString(getLang("683681", data.fin))
		CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprSweep, data.fin < data.need)
		self.needTime = data.fin < data.need and data.need or -1
	end
end

-- 取试炼英雄列表
function HeroAwakenTrialView:getGeneralList()
	local trialRewardConfig = self.hatCtrl:getTrialRewardConfig()
	self.trialGeneralList = {} 
	

	if not string.isNilOrEmpty(self.params.generalList) then 
		self.generalList = {}
		local list = string.split(self.params.generalList, "|")
        
		for index = #list , 1,-1 do 
			  local awake_challenge_btn = CCCommonUtilsForLua:getPropByIdGroup("general_base", list[index], "awake_challenge_btn")
   			  if awake_challenge_btn ~= "" and tonumber(awake_challenge_btn) == 1 then 
				 table.remove(list, index)
			  end 
		end 
		table.sort(list, function (a, b)
			return atoi(a) > atoi(b)
		end)
		-- generalId == "0" 从未开始试炼
		if self.generalId == "0" then
			self.generalId = list[1]
		end
		local chooseIndex = 0
		for k, v in ipairs(list) do
			local tmp = {
				generalId = v,
				canChoose = self.canChoose,
				isChoose = v == self.generalId and 1 or 0
			}
			if tmp.isChoose == 1 then
				chooseIndex = k
			end
			table.insert(self.generalList, tmp)
			if trialRewardConfig[v] then
				self.trialGeneralList[v] = trialRewardConfig[v]
			end
		end
		
		self:setChooseGeneralHead()
		local viewSize = self.ui.m_listTableView4:getViewSize()
		self.ui:setTableViewDataSource("m_listTableView4", self.generalList)
		if chooseIndex * 150 > viewSize.width then
			self.ui.m_listTableView4:setContentOffset(ccp(viewSize.width - chooseIndex * 150, 0))
		end
	end

	self:getDifficultyByGeneralId()
end

-- 获取难度列表
function HeroAwakenTrialView:getDifficultyByGeneralId()
	-- dump(self.difficultList, "difficultListdifficultList", 10)
	self.difficultList = self.trialGeneralList[self.generalId]
	self.hardList = {}
	local chooseIndex = 0
	if self.difficultList then
		for k, v in pairs(self.difficultList) do
			local tmp = {}
			tmp.canChoose = self.canChoose
			tmp.canTouch = true
			tmp.difficulty = atoi(k)
			tmp.type = 1
			tmp.isChoose = self.difficulty + 1 == atoi(k) and 1 or 0
			if tmp.isChoose == 1 then
				chooseIndex = k - 1
			end
			table.insert(self.hardList, tmp)
		end
		table.sort(self.hardList, function (a,b)
			return atoi(a.difficulty) < atoi(b.difficulty)
		end)
	end
	if self.difficulty + 1 >= #self.hardList then
		self.difficulty = #self.hardList - 1
	end
	
	local viewSize = self.ui.m_listTableView2:getViewSize()
	self.ui:setTableViewDataSource("m_listTableView2", self.hardList)
	if chooseIndex * 90 > viewSize.width then
		self.ui.m_listTableView2:setContentOffset(ccp(viewSize.width - chooseIndex * 90, 0))
	end
	self:getRewardByDifficulty()
	self:setPassTime()
end

-- 获取每个难度对应的奖励列表
function HeroAwakenTrialView:getRewardByDifficulty()
	self.ui.m_lblSubTitle1:setString(string.format("%s(%s%d)", getLang("683514"), getLang("683515"), self.difficulty+1))
	self.rewardList = {}
	if self.difficultList then
		self.rewardList = clone(self.difficultList[tostring(self.difficulty + 1)])
		if self.rewardList then
			table.sort(self.rewardList, function (a,b)
				return atoi(a.level) < atoi(b.level)
			end)
		end
	end
	self:createScoreRewardView()
end

-- 获取进度奖励数据
function HeroAwakenTrialView:getScoreRewardData()
	local data = {}
	local isCurProgress = self.generalId == self.params.generalId
						and self.difficulty == atoi(self.params.difficulty)
	local progress = isCurProgress and self.progress or 0
	for k, v in ipairs(self.rewardList or {}) do
		if progress >= atoi(v.level) 
		and v.state == "0" then
			local hasGet = true
			for _, vv in ipairs(self.noReceiveIndexTbl or {}) do
				if atoi(v.level) == atoi(vv) + 1 then
					hasGet = false
				end
			end
			v.state = hasGet and "1" or "2"
		end
		data[#data+1] = {reward=v.rewardid, state=v.state, target=atoi(v.level), rewardIndex=k, curPro=progress, maxPro=self.maxPro, hideRate = true, extReward={v.basic_rewardid}}
	end

	local function sortfunc(a,b)
		return tonumber(a.target) < tonumber(b.target) 
	end

	local this = self
	if data and #(data) > 0 then
		table.sort(data, sortfunc)
		local len = #(data)
		for i = 1, len do --插入bottom数据
			data[i].getRewardFunc = function()
				self.hatCtrl:reqOneReward(data[i].target)
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	return data
end

-- 创建进度奖励显示
function HeroAwakenTrialView:createScoreRewardView(progress)
	if progress then
		for k, v in ipairs(self.rewardList) do
			if atoi(v.level) == progress then
				v.state = "1"
			end
		end
		return
	end
	self.ui.m_rewardNode:removeAllChildren()
	local data = self:getScoreRewardData()
	if data and #data > 0 then
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data, 600)
		if view then
			self.ui.m_rewardNode:addChild(view)
		end
	end
end

-- 获取上一轮未领取的奖励，在试炼开始前弹窗领奖
function HeroAwakenTrialView:getNoReceiveIndexTbl()
	self.noReceiveIndexTbl = {}
	if not string.isNilOrEmpty(self.params.noReceiveReward) then
		local tmpTbl = string.split(self.params.noReceiveReward, "|")
		self.noReceiveIndexTbl = tmpTbl
	end
end

function HeroAwakenTrialView:showGetRewardView()
	local noReceiveRewardTbl = {}
	for _, v in ipairs(self.noReceiveIndexTbl) do
		for key, value in ipairs(self.rewardList or {}) do
			if atoi(value.level) == atoi(v) + 1 then
				table.insert(noReceiveRewardTbl, value.rewardid)
				table.insert(noReceiveRewardTbl, value.basic_rewardid)
			end
		end
	end

	if not table.isNilOrEmpty(noReceiveRewardTbl) 
	and self.canChoose 
	and atoi(self.params.startTime) <=0 then
		local param = {
			rewardTbl = noReceiveRewardTbl,
			monsterType = self.monsterType,
			difficulty = self.difficulty,
			progress = self.progress,
			maxProgress = #self.rewardList or 0,
		}
		self.ui.m_nodeBlock:setVisible(true)
		self.ui.m_nodeUnGetReward:removeAllChildren()
		local view = Drequire("game.hero.Awaken.Trial.HeroAwakenTrialGetRewardView"):create(param)
		self.ui.m_nodeUnGetReward:addChild(view)
	end
end

-- 设置海报和坐标
function HeroAwakenTrialView:setHeadView()
	self.ui.m_nodePos:removeAllChildren()
	local point = WorldController:call("getPointByIndex", atoi(self.params.pointId))
	if point.x == 1 and point.y == 1 then
		self.ui.m_sprBgName:setVisible(false)
	else
		local hyperText = "<s 18><c 4599f8ff><h " .. getLang("113104", point.x, point.y) .. "@1>"
		local pLabel = IFHyperlinkText:call("create", hyperText, cc.size(300,0), true, false)
		pLabel:setAnchorPoint(ccp(0.5, 0.5))
		self.ui.m_nodePos:addChild(pLabel)
		local function onRegisterHyper() 
			PopupViewController:call("removeAllPopupView")
			if SceneController:call("getCurrentSceneId") == 11 then
				WorldMapView:call("gotoTilePoint", point)
			else
				SceneController:call("gotoScene", 11, false, true, tonumber(self.params.pointId))
			end
		end
		local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
		pLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
	end
	
	self.ui.m_sprPoster:setSpriteFrame(utils.getSafeSpriteFrame("HAT_poster.png", ""))
end

-- 设置兵种列表
function HeroAwakenTrialView:setArmyTypeTable()
	self.armyList = self.hatCtrl:getTrialArmyTypeConfig()
	for k, v in ipairs(self.armyList or {}) do
		v.canChoose = self.canChoose
		v.canTouch = true
		v.isChoose = self.monsterType + 1 == k and 1 or 0
	end
	self.ui:setTableViewDataSource("m_listTableView3", self.armyList)
end

-- 设置底部显示
function HeroAwakenTrialView:setBottomView()
	local left = math.max(0, self.hatCtrl.generalAwakeChallengeMaxNum - self.hatCtrl.generalAwakeChallengeNum)
	self.ui.m_lblLeftTimes:setString(getLang("683531", left, self.hatCtrl.generalAwakeChallengeMaxNum))
	if atoi(self.params.startTime) > 0 then -- 试炼开始
		self.ui.m_btnTrail:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTrail, getLang("683581"))
	else
		self.ui.m_btnTrail:setEnabled(table.isNilOrEmpty(self.noReceiveIndexTbl)
		and left > 0)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTrail, getLang("683530"))
	end
end

-- 单个领奖后更新奖励显示
function HeroAwakenTrialView:updateRewardView(dict)
	local tbl = dictToLuaTable(dict)
	if tbl.progress then
		self:createScoreRewardView(atoi(tbl.progress))
	end
end

function HeroAwakenTrialView:updateSelectView(dict)
	local tbl = dictToLuaTable(dict)
	local idx = atoi(tbl.idx)
	if tbl.type == "general" then
		local generalId = self.generalList[idx].generalId
		if self.generalId ~= generalId then
			self.generalId = generalId
			self:setChooseGeneralHead()
			self:reloadView(idx, self.ui.m_listTableView4, self.generalList, 4)
			self:getDifficultyByGeneralId()
		end
	elseif tbl.type == "monster" then
		local monsterType = self.armyList[idx].index - 1
		if self.monsterType ~= monsterType then
			self.monsterType = monsterType
			self:reloadView(idx, self.ui.m_listTableView3, self.armyList, 3)
		end
	elseif tbl.type == "difficulty" then
		local difficulty = self.hardList[idx].difficulty - 1
		if self.difficulty ~= difficulty then
			self.difficulty = difficulty
			self:reloadView(idx, self.ui.m_listTableView2, self.hardList, 2)
			self:getRewardByDifficulty()
			self:setPassTime()
		end
	end
end

function HeroAwakenTrialView:setChooseGeneralHead()
	self.ui.m_nodeHead:removeAllChildren()
	local heroInfo = HeroManager.getHeroInfoById(self.generalId)
	local awakeLevel = HeroAwakeLevel.LV_NONE
	local maxAwakeLevel = HeroManager.getAwakeMaxLevel(self.generalId)
	if heroInfo then
		awakeLevel = heroInfo.awakeLevel
	end
	local nextAwakeLevel = math.min(awakeLevel+1, maxAwakeLevel)
	local awakeConfig = HeroManager.getHeroAwakeConfig(self.generalId, nextAwakeLevel)
	if awakeConfig then
		local iconStr = CCCommonUtilsForLua:call("getPropById", tostring(awakeConfig.awake_item), "icon")
		local headIcon = utils.getSafeSprite(iconStr .. ".png","blank.png")
		CCCommonUtilsForLua:setSpriteMaxSize(headIcon, 40, false)
		self.ui.m_nodeHead:addChild(headIcon)
	end
end

function HeroAwakenTrialView:reloadView(idx, tableView, souceData, index)
	for k, v in ipairs(souceData) do
		v.isChoose = k == idx and 1 or 0
	end

	if tableView and self.offset[index] then
		self.offset[index] = tableView:getContentOffset()
	end
	tableView:reloadData()
	if self.offset[index] then
		tableView:setContentOffset(self.offset[index])
	else
		self.offset[index] = tableView:getContentOffset()
	end
end

function HeroAwakenTrialView:hideBlockView()
	self.ui.m_nodeBlock:setVisible(false)
end

function HeroAwakenTrialView:onEnter()
	registerScriptObserver(self, self.updateView, "MsgUpdateHeroTrialAwakenView")
	registerScriptObserver(self, self.updateRewardView, "MsgUpdateHeroTrialAwakenRewardView")
	registerScriptObserver(self, self.updateSelectView, "MsgHeroAwakenTrialViewSelected")
	registerScriptObserver(self, self.hideBlockView, "MsgHeroAwakenTrialGetReward")
end

function HeroAwakenTrialView:onExit()
	unregisterScriptObserver(self, "MsgUpdateHeroTrialAwakenView")
	unregisterScriptObserver(self, "MsgUpdateHeroTrialAwakenRewardView")
	unregisterScriptObserver(self, "MsgHeroAwakenTrialViewSelected")
	unregisterScriptObserver(self, "MsgHeroAwakenTrialGetReward")
end

function HeroAwakenTrialView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

-- 开启试炼
function HeroAwakenTrialView:onClickTrail()
	self.hatCtrl:reqTrail(self.difficulty, self.monsterType, self.generalId, self.params.pointId)
end

function HeroAwakenTrialView:onClickTips()
	local params = {}
	params.title = getLang("683512")
    params.info = getLang("683513") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function HeroAwakenTrialView:onClickTips2()
	local params = {
		monsterType = self.monsterType + 1,
		difficulty = self.difficulty + 1
	}
	local view = Drequire("game.hero.Awaken.Trial.HeroAwakenTrialBuffView"):create(params)
	PopupViewController:addPopupView(view)
end

function HeroAwakenTrialView:onCloseClick()
	PopupViewController:call("removePopupView", self)
end

-- 扫荡
function HeroAwakenTrialView:onClickAttackAll()
	if not self.canChoose then
		LuaController:flyHint("","",getLang("683580"))
		return 
	end
	if self.needTime > -1 then
		LuaController:flyHint("","",getLang("683682", self.needTime))
	else
		self.hatCtrl:reqSweep(self.difficulty, self.generalId)
	end
end

return HeroAwakenTrialView
