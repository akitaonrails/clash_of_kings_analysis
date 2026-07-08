--[[ 
	试炼宝箱界面
 ]]
local FestivalActivitiesBattlePassBoxView = class("FestivalActivitiesBattlePassBoxView", function() return PopupBaseView:create() end)

local default_ccb_ui = "game.activity.BattlePassNew.FestivalActivitiesBattlePassBoxView_ui"

function FestivalActivitiesBattlePassBoxView:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
    self.controller =  require("game.activity.BattlePassNew.FestivalActivitiesBattlePassControllerNew").getInstance()
end

function FestivalActivitiesBattlePassBoxView:create(actId, ccb_ui)
	self.actId = actId
	CCLoadSprite:call("loadDynamicResourceByName", "57394_face")
  	CCLoadSprite:call("doResourceByCommonIndex",3, true)

	local node = FestivalActivitiesBattlePassBoxView.new(actId, ccb_ui)
	registerTouchHandler(node)
    node:setTouchEnabled(true)
	if node:initNode() then return node end
end

function FestivalActivitiesBattlePassBoxView:initNode( )	  
	if table_is_empty(self.controller.openBoxCfg) then
		return false
	end

	-- 适配背景图
	local _winSize = self.ui.m_root:getContentSize()
	local _picSize = self.ui.m_bgSpr:getContentSize()
	local _scale = math.max(_winSize.width / _picSize.width, _winSize.height / _picSize.height)
	self.ui.m_bgSpr:setScale(_scale)

	self.itemIdTbl = {}
	local cost = self.controller.openBoxCfg.cost
	local costArr = string.split(cost, "|")
	for i = 1, #costArr do
		local itemArr = string.split(costArr[i], ";")
		if #itemArr > 1 then
			self.itemIdTbl[#self.itemIdTbl + 1] = itemArr[1]
		end
	end
	self.ui.m_boxCloseS:setVisible(true)
	self.ui.m_boxS:setVisible(false)
	self:updateData()
	-- self.ui.m_showAvatarNode:setVisible(false)
	local castle_id = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "battlePass_avatar", "k7") or ""
	if castle_id == "" then
		self.ui.m_showAvatarNode:setVisible(false)
	else		
		local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",castle_id,"icon")..".png"
		local spr = CCLoadSprite:createSprite(iconName,RewardTypeConfig.R_GOODS)
		self.ui.m_avatarIcon:addChild(spr)
		local params = {}
		--params.tblParticles = self:getItemParticle(itemData.itemId,itemData.type)
		params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
		params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
		params.isCreateNewParNode = true
		params.scale =1
		self.ui.m_avatarIcon:addChild(createParticlesNode(params))
	end
	return true
end

function FestivalActivitiesBattlePassBoxView:addBoxAni(type)
	local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
	local dpath = wpath .. "dresource/"
	local json = dpath .. "skinparticle/battlePassBox.json"
	local atlas = dpath .. "sk_battlePassBox_face.atlas"
	local actionName = "start"
	local isLoop = false
	if type and type == 2 then
		actionName = "loop"
		isLoop = true
	end
	self.ui.m_boxAniNode:removeAllChildren()
	local function reqGetRwdCmd()
		-- GameController:call("getInstance"):call("showWaitInterface")
		-- self.controller:reqGetBoxRewardData(self.actId, 1)
	end
    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, actionName, isLoop) --初始状态都是待机
			self.ui.m_boxAniNode:addChild(animationObj)
			if not isLoop then
				animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
			end
		else
			reqGetRwdCmd()
		end
	else
		reqGetRwdCmd()
    end
end

function FestivalActivitiesBattlePassBoxView:spineEventHandler(event)
	if event ~= nil and event.type == "complete" then
        local ani_name = event.animation
		if ani_name == "start" then
			self:addBoxAni(2)
			GameController:call("getInstance"):call("showWaitInterface")
			self.controller:reqGetBoxRewardData(self.actId, 1)
		end
	end
end

function FestivalActivitiesBattlePassBoxView:onEnter()
	registerScriptObserver(self, self.updateData, MSG_REFREASH_TOOL_DATA)
	registerScriptObserver(self,self.getBoxReward,"FestivalActivitiesBattlePassBoxView.getBoxRwd")
	registerScriptObserver(self, self.refreshToolNum, PAYMENT_COMMAND_RETURN)
    self:setTitleName(getLang("660031"))
end

function FestivalActivitiesBattlePassBoxView:onExit()
	unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
	unregisterScriptObserver(self,"FestivalActivitiesBattlePassBoxView.getBoxRwd")
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function FestivalActivitiesBattlePassBoxView:updateData()
	if #self.itemIdTbl < 2 then
		return
	end
	local boxNum = self:getItemNumById(self.itemIdTbl[1])
	local keyNum = self:getItemNumById(self.itemIdTbl[2])
	self.ui.m_boxL:setString(getLang("660046", boxNum))
	self.ui.m_keyL:setString(keyNum)
end

function FestivalActivitiesBattlePassBoxView:refreshToolNum(ref)
	local id = ref and ref:getCString()
	Dprint("hxq refreshToolNum--",id)
	if id and id == "764079" or id == "764081" then
		local keyNum = self:getItemNumById(self.itemIdTbl[2])
		self.ui.m_keyL:setString(keyNum)
	end

	if id and (id == "764080" or id == "764082") then
		local boxNum = self:getItemNumById(self.itemIdTbl[1])
		self.ui.m_boxL:setString(boxNum)
	end
end

function FestivalActivitiesBattlePassBoxView:getItemNumById( itemId )
	local info = ToolController:call("getToolInfoByIdForLua",tonumber(itemId)) --//获取新手迁城道具
    local itemNum = info ==nil and 0  or info:call("getCNT")
    return itemNum
end

function FestivalActivitiesBattlePassBoxView:onTouchBegan(x, y)
    return true
end

function FestivalActivitiesBattlePassBoxView:onTouchMoved(x, y)

end

function FestivalActivitiesBattlePassBoxView:onTouchEnded(x, y)
	--PopupViewController:call("goBackPopupView")	-- body
end

function FestivalActivitiesBattlePassBoxView:onClickBack()
	PopupViewController:call("goBackPopupView")	-- body
end

function FestivalActivitiesBattlePassBoxView:onClicklLibaoBtn()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("215974")
	if view then
		PopupViewController:call("addPopupView", view)
	else
		--660073=宝箱已售罄，快去参与活动吧！
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("660073"))
	end
end

function FestivalActivitiesBattlePassBoxView:onClickBtnAddBox()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("215973")
	if view then
		PopupViewController:call("addPopupView", view)
	else
		--660073=宝箱已售罄，快去参与活动吧！
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("660073"))
	end
end

function FestivalActivitiesBattlePassBoxView:onClickOpenBtn( )
	local boxNum = self:getItemNumById(self.itemIdTbl[1])
	if boxNum == 0 then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("215973")
		if view then
			--E100165=道具数量不足
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100165"))
			PopupViewController:call("addPopupView", view)
		else
			--660073=宝箱已售罄，快去参与活动吧！
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("660073"))
		end
		return
	end
	if #self.itemIdTbl > 1 and self:getItemNumById(self.itemIdTbl[2]) > 0 then
		self.ui.m_boxCloseS:setVisible(false)
		self.ui.m_boxS:setVisible(false)
		self:addBoxAni(1)
		self.ui.m_btnOpen:setEnabled(false)
		return
	end
	if #self.itemIdTbl > 1 then
		local function confirm()
	       	Dprint("clyconfirm") 
	    	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("215974")
    		PopupViewController:call("addPopupView", view)
	    end
	    local _tips = getLang("660048")
	    YesNoDialog:call("showYesNoFun",_tips, cc.CallFunc:create(confirm),getLang("301146"), nil, getLang("cancel_btn_label"))
	end
end

function FestivalActivitiesBattlePassBoxView:onClickPreBtn()
	local view = Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassBoxPreView"):create(self.actId)
    PopupViewController:addPopupView(view)
end

function FestivalActivitiesBattlePassBoxView:getBoxReward(dict)
	self.ui.m_btnOpen:setEnabled(true)
	local tbl = dictToLuaTable(dict)
	if tbl.commonRewardArray then
		local allRewards = {}
		for k, v in pairs(tbl.extraRewardArray) do --稀有道具，添加特效
			v.isBling = true
			v.blingScale = 1.1
			allRewards[#allRewards + 1] = v
		end
		for k, v in pairs(tbl.commonRewardArray) do
			allRewards[#allRewards + 1] = v
		end		
		local function callBack()
			self.ui.m_boxAniNode:removeAllChildren()
			self.ui.m_boxCloseS:setVisible(true)
			self.ui.m_boxS:setVisible(false)		
			createTableFlyReward(allRewards)
		end
		local view = Drequire("game.CommonPopup.RewardShowAndGetNewView").create(allRewards, getLang("9200137"))
		if not view then
			callBack() 
			return 
		end
		view:setCalllBack(callBack)
		PopupViewController:call("addPopupView", view)      
    end
end
function FestivalActivitiesBattlePassBoxView:onClickShowAvatar()
	local view = Drequire("game.activity.BattlePassNew.BattlePassAvatarPreView"):create()
	PopupViewController:addPopupView(view)
end
return FestivalActivitiesBattlePassBoxView