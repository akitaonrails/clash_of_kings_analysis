--[[ 
	试炼宝箱界面
    2019.8.26   Awen
 ]]
local BattlePassBoxView = class("BattlePassBoxView", function() return PopupBaseView:create() end)
local BattlePassController = require("game.activity.battlepass6.BattlePassController").getInstance()
local MAXSHOWNUM = 4
function BattlePassBoxView.create()
	local view = BattlePassBoxView.new()
	Drequire("game.activity.battlepass6.BattlePassBoxView_ui"):create(view, 0)
	if view:initView() then return view end
end

function BattlePassBoxView:initView()
	if table_is_empty(BattlePassController.openBoxCfg) then
		return false
	end
	
	CCLoadSprite:call("loadDynamicResourceByName", "57394_face")

	-- 适配背景图
	local _winSize = self.ui.m_root:getContentSize()
	local _bgFrame = CCLoadSprite:call("getSF", "BattlePass_chest_bg.png")
	if _bgFrame then
		self.ui.m_bgSpr:setSpriteFrame(_bgFrame)
	end
	local _picSize = self.ui.m_bgSpr:getContentSize()
	local _scale = math.max(_winSize.width / _picSize.width, _winSize.height / _picSize.height)
	self.ui.m_bgSpr:setScale(_scale)
 
	self.v_itemIds = {}
	local _costArr = string.split(BattlePassController.openBoxCfg.cost, "|")	--215973;1|215974;1
	for i = 1, #_costArr do
		local itemArr = string.split(_costArr[i], ";")
		if #itemArr > 1 then
			self.v_itemIds[#self.v_itemIds + 1] = itemArr[1]
		end
	end
	self.ui.m_btnBox:setVisible(true)
	self.ui.m_sprBoxOpen:setVisible(false)
	--碎片合成
	self.itemKeyPiece = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", "57394", "para1")
	
	local itemData = {itemId = self.itemKeyPiece, type = 0}
	LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_nodeItemPiece, 60, nil, nil, nil, true)
	--BattlePassController.notice =  {{item = "招募卡:死亡骑士x500", name = "[8901]S**", time = 1604633083635,uid =  "6667558550002041"},{item = "招募卡:死亡骑士x500", name = "[8901]S**", time = 1604633083635,uid =  "6667558550002041"},{item = "招募卡:死亡骑士x500", name = "[8901]S**", time = 1604633083635,uid =  "6667558550002041"},{item = "招募卡:死亡骑士x500", name = "[8901]S**", time = 1604633083635,uid =  "6667558550002041"}}
	self:createCircleNotice(BattlePassController.notice,self.ui.m_nodeNotice)
	local dy = #BattlePassController.notice >=MAXSHOWNUM and 0 or (MAXSHOWNUM - #BattlePassController.notice)* 56
	self.ui.m_nodePreview:setPositionY(self.ui.m_nodePreview:getPositionY()+dy)
	self.ui.m_nodeAvatar:setPositionY(self.ui.m_nodeAvatar:getPositionY()+ dy)
	self:updateData()

	local _avatarId = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "battlePass_avatar", "k7") or ""
	if _avatarId == "" then
		self.ui.m_nodeAvatar:setVisible(false)
	else		
		local _iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",_avatarId,"icon")..".png"
		local _iconSpr = CCLoadSprite:createSprite(_iconName,RewardTypeConfig.R_GOODS)
		self.ui.m_nodeAvatarIcon:addChild(_iconSpr)

		local _params = {}
		_params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
		_params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
		_params.isCreateNewParNode = true
		_params.scale = 1
		self.ui.m_nodeAvatarIcon:addChild(createParticlesNode(_params))
	end

	-- 提前加载预览奖励
	local _rewardArr = {}
    table.insert( _rewardArr, BattlePassController.commonRewardId)
    table.insert( _rewardArr, BattlePassController.grandPrizeId)
    table.insert( _rewardArr, BattlePassController.seniorRewardId)
	GlobalData:call("shared"):call("requestMultiRewardData", _rewardArr)
	
	
	return true
end

function BattlePassBoxView:updateData()
	if #self.v_itemIds < 2 then
		return
	end
	local _boxNum = self:getItemNumById(self.v_itemIds[1])
	local _keyNum = self:getItemNumById(self.v_itemIds[2])
	local minNum = math.min(_boxNum,_keyNum)
	minNum = math.min(minNum,10)
	if minNum <= 1 then
		self.ui.openOnceOrTenthNode:setVisible(false)
		self.ui.openOnceNode:setVisible(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOpen, getLang("176825", 1))
	else
		-- self.ui.openOnceNode:setVisible(false)
		--self.ui.m_btnOpenMany:setButtonTitle(getLang("176825", minNum))
		self.ui.openOnceOrTenthNode:setVisible(true)
		self.ui.openOnceNode:setVisible(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOpenOnce, getLang("176825", 1))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOpenMany, getLang("176825", minNum))
	end

	self.ui.m_labelBox:setString(getLang("660046", _boxNum))	--660046=拥有宝箱:{0}
	self.ui.m_labelKey:setString(_keyNum)
	self.ui.m_labelKeyPiece:setString(getToolCount(self.itemKeyPiece))
end

function BattlePassBoxView:refreshToolNum(ref)
	local id = ref and ref:getCString()
	if id then
		if id == "764079" or id == "764081" then
			local _keyNum = self:getItemNumById(self.v_itemIds[2])
			self.ui.m_labelKey:setString(_keyNum)
		end
	
		if id == "764080" or id == "764082" then
			local _boxNum = self:getItemNumById(self.v_itemIds[1])
			self.ui.m_labelBox:setString(getLang("660046", _boxNum))	--660046=拥有宝箱:{0}
		end
	end
end

function BattlePassBoxView:getItemNumById( itemId )
	local info = ToolController:call("getToolInfoByIdForLua",tonumber(itemId))
	local itemNum = (info == nil) and 0 or info:call("getCNT")
	return itemNum
end

-- 播放箱子动画
function BattlePassBoxView:showBoxAni(type,num)
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .. "skinparticle/battlePassBox.json"
	local atlas = dpath .. "sk_battlePassBox_face.atlas"
	local actionName = "start"
	local isLoop = false
	if type and type == 2 then
		actionName = "loop"
		isLoop = true
	end

	self.ui.m_nodeAni:removeAllChildren()
	Dprint('BattlePassBoxView:showBoxAni', tostring(cc.FileUtils:getInstance():isFileExist(json)), json)
	Dprint('BattlePassBoxView:showBoxAni', tostring(cc.FileUtils:getInstance():isFileExist(atlas)), atlas)

	if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then 
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then 
			animationObj:setToSetupPose()
			animationObj:setAnimation(0, actionName, isLoop) --初始状态都是待机
			self.ui.m_nodeAni:addChild(animationObj)
			if not isLoop then
				animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event,num) end, spEventType.SP_ANIMATION_COMPLETE)
			end
		end
	else
		GameController:call("getInstance"):call("showWaitInterface")
		BattlePassController:reqGetBoxRewardData(num)
	end
end

-- spine回调
function BattlePassBoxView:spineEventHandler(event,num)
	if event ~= nil and event.type == "complete" then
		local ani_name = event.animation
		if ani_name == "start" then
			self:showBoxAni(2)
			GameController:call("getInstance"):call("showWaitInterface")
			BattlePassController:reqGetBoxRewardData(num)
		end
	end
end

function BattlePassBoxView:getBoxReward(dict)
	self.ui.m_btnOpen:setEnabled(true)
	self.ui.m_btnOpenMany:setEnabled(true)
	self.ui.m_btnOpenOnce:setEnabled(true)
	local tbl = dictToLuaTable(dict)
	if tbl.commonRewardArray then
		local allRewards = {}
		for k, v in pairs(tbl.extraRewardArray or {}) do --稀有道具，添加特效
			v.isBling = true
			v.blingScale = 1.1
			allRewards[#allRewards + 1] = v
		end
		for k, v in pairs(tbl.commonRewardArray or {}) do
			allRewards[#allRewards + 1] = v
		end		
		local function callBack()
			self.ui.m_nodeAni:removeAllChildren()
			self.ui.m_btnBox:setVisible(true)
			self.ui.m_sprBoxOpen:setVisible(false)		
			createTableFlyReward(allRewards)
		end
		local view = Drequire("game.activity.battlepass6.BattlePassRewardShow").create(allRewards, getLang("9200137"))
		if not view then
			callBack() 
			return 
		end
		view:setCalllBack(callBack)
		PopupViewController:call("addPopupView", view)      
	end
end

function BattlePassBoxView:onEnter()
	--self.ui.openOnceNode:setVisible(false)
	local _boxNum = self:getItemNumById(self.v_itemIds[1])
	local _keyNum = self:getItemNumById(self.v_itemIds[2])
	local minNum = math.min(_boxNum,_keyNum)
	minNum = math.min(minNum,10)
	if minNum <= 1 then
		self.ui.openOnceOrTenthNode:setVisible(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOpen, getLang("176825", 1))
	else
		self.ui.openOnceNode:setVisible(false)
		--self.ui.m_btnOpenMany:setButtonTitle(getLang("176825", minNum))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOpenOnce, getLang("176825", 1))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOpenMany, getLang("176825", minNum))
	end
	self:setTitleName(getLang("660031"))	--660031=试炼宝箱
	registerScriptObserver(self, self.updateData, MSG_REFREASH_TOOL_DATA)
	registerScriptObserver(self, self.getBoxReward,"BattlePassBoxView.getBoxRwd")
	registerScriptObserver(self, self.refreshToolNum, PAYMENT_COMMAND_RETURN)
end

function BattlePassBoxView:onExit()
	unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
	unregisterScriptObserver(self, "BattlePassBoxView.getBoxRwd")
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

-- 点击奖励预览
function BattlePassBoxView:onClickBtnPreview()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.activity.battlepass6.BattlePassBoxPreView").create()
	PopupViewController:addPopupView(view)
end

-- 点击avatar皮肤
function BattlePassBoxView:onClickBtnAvatar()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.activity.BattlePassNew.BattlePassAvatarPreView"):create()
	PopupViewController:addPopupView(view)
end

-- 点击购买宝箱
function BattlePassBoxView:onClickBtnBuyBox()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.v_itemIds[1])
	if view then
		PopupViewController:call("addPopupView", view)
	else
		--660073=宝箱已售罄，快去参与活动吧！
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("660073"))
	end
end

-- 点击购买钥匙
function BattlePassBoxView:onClickBtnBuyKey()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.v_itemIds[2])
	if view then
		PopupViewController:call("addPopupView", view)
	else
		-- 664014=钥匙已售罄，请通过活动获取
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("664014"))
	end
end
function BattlePassBoxView:onClickBtnComposeKey()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.activity.battlepass6.BattlePassItemCompose"):create(self.itemKeyPiece)
	if view then
		PopupViewController:call("addPopupView", view)
	end

end

function BattlePassBoxView:onBtnMore()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if table.isNilOrEmpty(BattlePassController.notice) then
		CCCommonUtilsForLua:call("flyHint", "", "",getLang('9461478'))
		return
	end
	local view = Drequire("game.activity.battlepass6.BattlePassNoticeView"):create(BattlePassController.notice)
	PopupViewController:addPopupView(view)
end
-- 点击开启宝箱
function BattlePassBoxView:onClickBtnOpen()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local _boxNum = self:getItemNumById(self.v_itemIds[1])
	if _boxNum == 0 then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.v_itemIds[1])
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

	if #self.v_itemIds > 1 and self:getItemNumById(self.v_itemIds[2]) > 0 then
		self.ui.m_btnBox:setVisible(false)
		self.ui.m_sprBoxOpen:setVisible(false)
		self:showBoxAni(1,1)
		self.ui.m_btnOpen:setEnabled(false)
		self.ui.m_btnOpenMany:setEnabled(false)
		self.ui.m_btnOpenOnce:setEnabled(false)
		return
	end

	if #self.v_itemIds > 1 then
		local function confirm()
			local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.v_itemIds[2])
			PopupViewController:call("addPopupView", view)
		end
		--660048=钥匙数量不足	301146=购买	cancel_btn_label=取消
		YesNoDialog:call("showYesNoFun",getLang("660048"),cc.CallFunc:create(confirm),getLang("301146"), nil, getLang("cancel_btn_label"))
	end
end

-- 开启多个宝箱
function BattlePassBoxView:onClickBtnOpenMany()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local _boxNum = self:getItemNumById(self.v_itemIds[1])
	local _keyNum = self:getItemNumById(self.v_itemIds[2])
	local num = math.min(_keyNum,_boxNum)
	num = math.min(num,10)
	if _boxNum == 0 then
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.v_itemIds[1])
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

	if #self.v_itemIds > 1 and _keyNum > 0 then
		self.ui.m_btnBox:setVisible(false)
		self.ui.m_sprBoxOpen:setVisible(false)
		self:showBoxAni(1,num)
		self.ui.m_btnOpenMany:setEnabled(false)
		self.ui.m_btnOpenOnce:setEnabled(false)
		return
	end

	if #self.v_itemIds > 1 then
		local function confirm()
			local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.v_itemIds[2])
			PopupViewController:call("addPopupView", view)
		end
		--660048=钥匙数量不足	301146=购买	cancel_btn_label=取消
		YesNoDialog:call("showYesNoFun",getLang("660048"),cc.CallFunc:create(confirm),getLang("301146"), nil, getLang("cancel_btn_label"))
	end
end

function BattlePassBoxView:createCircleNotice(noticeTbl,parent)
	local len = #noticeTbl
	self.ui.m_nodeNews:setVisible(len > 0)
	if len == 0 then return end
	
	self.ui.m_nodeMore:setVisible(len > MAXSHOWNUM)
	 self.realShowNum = MAXSHOWNUM + 1
	local noticeCellList = {}
	local node = cc.Node:create()
	local y = 0
	for i = 1, self.realShowNum do
		if noticeTbl[i] then
			local cell = Drequire("game.activity.battlepass6.BattlePassBoxCell"):create()
			self.cellHeight = cell:getContentSize().height
			node:addChild(cell)
			cell:refreshCell(noticeTbl[i])
			y = y + self.cellHeight
			cell:setPositionY((	- y))
			noticeCellList[i] =  cell
		end
	end
	local parentSize = parent:getContentSize()
	local clipNode = CCClipNode:call("create", parentSize.width, parentSize.height)
	clipNode  = tolua.cast(clipNode , "cc.Node")
	clipNode:addChild(node)
	node:setPositionY(parentSize.height)
	parent:removeAllChildren()
	parent:addChild(clipNode)
	if len > MAXSHOWNUM then
		---开启滚动
		self.topIndex = 0
		local sequence = cc.Sequence:create(utils.getDelayAction( 1, function (  )
			self:runNoticeAction(noticeTbl,noticeCellList)
		end ))
		local action = cc.RepeatForever:create(sequence)
		node:runAction(action)
	end
      
end
function BattlePassBoxView:runNoticeAction(noticeTbl,noticeCellList)
	self.topIndex = self.topIndex % #noticeTbl
	for i, v in ipairs(noticeCellList) do
		local index = self.topIndex + i 
		local data = noticeTbl[index]
		if data then
			local actionTime = 0.4
			
			local dy = v:getPositionY() + self.cellHeight
			local function callBack()
				if dy >= 0 then
					v:setPositionY(- self.realShowNum * self.cellHeight)
					v:refreshCell(noticeTbl[index])
				end
			end
			local moveto = cc.MoveTo:create(actionTime, cc.p(0, dy))
			local func = cc.CallFunc:create(callBack)
			local sequence = cc.Sequence:create(moveto, func)
			v:runAction(sequence)
		end

	end

end

return BattlePassBoxView