local FestivalActivitiesBattlePassNode = class("FestivalActivitiesBattlePassNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesBattlePassNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesBattlePassNode_v2_ui"
end
function FestivalActivitiesBattlePassNode:ctor(actId, ccb_ui)
	local dynamicRes = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  actId, "dynamicRes")
    local res = dynamicRes ~= "" and dynamicRes or "battlepass_face"
    CCLoadSprite:call("loadDynamicResourceByName",res)
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self.showMap = {}
	self.controller= require("game.FestivalActivities.FestivalActivitiesBattlePassController").getInstance()
	self:initBase()
	
end

function FestivalActivitiesBattlePassNode:create(actId, ccb_ui)
	local node = FestivalActivitiesBattlePassNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesBattlePassNode:initNode( )
	--dump("override me")	
	return true
end

function FestivalActivitiesBattlePassNode:initBase()	
	--添加界面效果以及动画
	--local para6 = "sk_bp_target.atlas|bp_target.json|rose1;rose2;rose3;rose4|0,-65"
	local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
	local aniStr = string.split(para2,"|")
	if #aniStr > 2 then
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		
		self.animation = self:createAnimation(aniStr[1],aniStr[2])
		if self.animation then
			local aniName = string.split(aniStr[3],";")
			self.aniName = aniName		
			
			local pos = string.split(aniStr[4],",")
			if #pos > 1 then
				self.animation:setPosition(cc.p(tonumber(pos[1]),tonumber(pos[2])))
			end
			self.animation:setVisible(false)
			self.ui.m_aniNode:addChild(self.animation)			
		end
	end  
	---背景图
	
	local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	--para1 = "BG_Valentine_ad_rose.png|0,8"
	local bgStr = string.split(para1,"|")
	local bg = CCLoadSprite:createSprite( bgStr[1] or "")
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)
	if bgStr[2] then
		local pos = string.split(bgStr[2],",")
		if #pos > 1 then
			bg:setPosition(cc.p(tonumber(pos[1]),tonumber(pos[2])))
		end
	end

	----消耗道具 
	--local para5 = "36003889;36003890;36003891;36003892"
	local para5 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para5")
	self.itemData = string.split(para5,";")	
	for i = 1, 4 do
		if self.itemData[i] then
		   self.ui["m_nodeItem"..i]:removeAllChildren()
		   local data = {}
		   data.itemId = self.itemData[i]
		   data.type = 0		  
		   LibaoCommonFunc.createItemInfoShow(data, self.ui["m_nodeItem"..i], 40, nil, nil, nil, true) 
		   self.ui["m_nodeItem"..i]:getChildByTag(GOODS_BG_TAG):setVisible(false)
		   
		end		
	end

    self.controller:reqData(self.actId)
end


function FestivalActivitiesBattlePassNode:refreshUI()
	local nextLevel = self.controller.level + 1
	local enoughCount = 0
	for i = 1, 4 do		
		if  self.itemData[i] then
			local needItem = self.controller.levelData[nextLevel] and self.controller.levelData[nextLevel].needItem or nil
			local needNum = needItem and needItem[self.itemData[i]] or 0
			local num = getToolCount(self.itemData[i])
			self.ui["m_lbNeedNum"..i]:setString(num.."/"..needNum)    
			self.ui["m_lbNeedNum"..i]:setColor(num >= needNum and ccc3(255,255,255) or ccc3(255,0,0))	
			if num >= needNum then
				enoughCount = enoughCount + 1
			end				
		end		
	end	
	self.ui.m_donateBtn:setEnabled(self.controller.level < self.controller.maxLevel and enoughCount >= #self.itemData)
	local levelStr = self.controller.level < self.controller.maxLevel and 	self.controller.level or (self.controller.level.."(max)")
	self.ui.m_lbLevel:setString("Lv."..levelStr)       
	self.ui:setTableViewDataSource("m_listView", self.controller.levelRank)	
	if self.animation and self.aniName and self.aniName[self.controller.makeTargetStage] then
		self.animation:setVisible(true)
		self.animation:setAnimation(0, self.aniName[self.controller.makeTargetStage]  , true)		
	end
	if not self.maxRewardNode then
		self.maxRewardNode = Drequire("game.FestivalActivities.FestivalActivitiesBattlePassCell"):create()
		self.ui.m_nodeLevelMax:addChild(self.maxRewardNode)
		self.maxRewardNode:addEffect()
	end
	self.maxRewardNode:refreshCell(self.controller.maxLevel)
	self.ui.m_goldTxt:setString(self.controller.gold)
	self.ui.m_unlockBtn:setEnabled(not self.controller.isUnlock or self.controller.rewardNum > 0)
	self.ui.m_nodeLock:setVisible(not self.controller.isUnlock)
    self.ui.m_lbUnlovk:setVisible(self.controller.isUnlock)
end


function FestivalActivitiesBattlePassNode:createAnimation( fileName,jsonName)
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. fileName	
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then			
			return animationObj
		end
	end
	return nil
end

function FestivalActivitiesBattlePassNode:EndHintAnim1()
    if self.m_HintSpr then
        self.m_HintSpr:stopAllActions()
        self.m_HintSpr:setOpacity(255)
        local function laFunc() self:EndHintAnim() end
        local funcall1= cc.CallFunc:create(laFunc)
        local delatTime1 = cc.DelayTime:create(0.05) --CCActionInterval
        local iconRotate1 = cc.ScaleTo:create(0.1, 1)
        self.m_HintSpr:runAction(cc.Sequence:create(iconRotate1,delatTime1,funcall1))
    end
end

function FestivalActivitiesBattlePassNode:EndHintAnim()
    if self.m_HintSpr then
        self.m_HintSpr:stopAllActions()
        self.m_HintSpr:runAction(cc.FadeOut:create(0.1))
    end
end



function FestivalActivitiesBattlePassNode:showUpPar()
	--dump("override me")
	local params = {}
	params.tblParticles = {"yingLvup_0.plist","yingLvup_7.plist","yingLvup_4.plist","yingLvup_3.plist","yingLvup_2.plist"}
	params.tblPositions = {cc.p(0,25),cc.p(0,80),cc.p(0,80),cc.p(0,80),cc.p(0,80)}
	params.isCreateNewParNode=true
	self.ui.m_nodeAni:addChild(createParticlesNode(params))
end

function FestivalActivitiesBattlePassNode:onEnter()
	registerScriptObserver(self,self.refreshUI,"FestivalActivitiesBattlePassNode_refreshui")
end

function FestivalActivitiesBattlePassNode:onExit()	
	unregisterScriptObserver(self,"FestivalActivitiesBattlePassNode_refreshui")	
end

function FestivalActivitiesBattlePassNode:tableCellTouched(tab, cell)
	if cell then
		local level = cell:getCellLevel()
		local canReward = self.controller:isCanGetReward(level)			
		if canReward and level > 0 then
			self.controller:reqReward(self.actId, level)
		end
    end
end
function FestivalActivitiesBattlePassNode:showDonateAni()	
	local aniNode = cc.Node:create()
    self.ui.m_nodeAni:addChild(aniNode)
    local fromPos = self.ui.m_nodeAni:convertToNodeSpace(self.ui.m_donateNode:convertToWorldSpace(cc.p(0,0)))
    local toPos = self.ui.m_nodeAni:convertToNodeSpace(self.ui.m_parNode:convertToWorldSpace(cc.p(0,0)))
    local moveto = cc.MoveTo:create(0.3, toPos)
    aniNode:setPosition(fromPos)
    local params = {}
    params.isCreateNewParNode = true
    params.tblParticles = {"ying_expF_3_gold.plist"}
    aniNode:addChild(createParticlesNode(params))
    local action = cc.Sequence:create(moveto, cc.DelayTime:create(0.2), cc.ScaleTo:create(0.3, 0), cc.Hide:create())
    aniNode:runAction(action)
end
function  FestivalActivitiesBattlePassNode:onClickMaxLevel( ... )
	-- body
	
	if not self.maxRewardNode then return end
	self:tableCellTouched(nil,self.maxRewardNode)
end
function FestivalActivitiesBattlePassNode:onClickHelp()
	local helpId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
	helpId = helpId ~= "" and helpId or "670713"
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(helpId))
	PopupViewController:addPopupView(view)
end

function FestivalActivitiesBattlePassNode:onAddClick(pSender, event )
	local tag = tolua.cast(pSender,"cc.Node"):getTag()
	if tag < 1 and tag > 4  then return end	
    if self.itemData and self.itemData[tag] then 
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemData[tag])
		PopupViewController:call("addPopupView", view)
	end
end
function FestivalActivitiesBattlePassNode:onClickDonate()
	self:showDonateAni()
	self.controller:reqDonate(self.actId)
end

function FestivalActivitiesBattlePassNode:onClickUnlock()

	if self.controller.isUnlock then
		--一键领奖
        self.controller:reqReward(self.actId,0,"festivalview.reward1")
		return
	end
	if GlobalDataCtr.getPlayerGold() < atoi(self.controller.gold) then
		YesNoDialog:call("gotoPayTips")
		return
	end	
	local function confirm()
		self.controller:reqUnlockReward(self.actId)	
		self.ui.m_unlockBtn:setEnabled(false)
	end
	YesNoDialog:show(getLang("350079", CC_CMDITOA(self.controller.gold)), confirm) 
end

return FestivalActivitiesBattlePassNode