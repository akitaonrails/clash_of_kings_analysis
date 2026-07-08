BattlePassChestNew = class("BattlePassChestNew", PopupBaseView)

local maxShowNum = 4

function BattlePassChestNew:ctor()
    Drequire("game.activity.battlepass6.BattlePassChestNew_ui"):create(self, 0)
    self.controller = BattlePassControllerNew.getInstance()

    local keyCount, keyItemId = self.controller:getKeyInfo()
    self.ui.m_pKeyCount:setString(tostring(keyCount))
    local itemData = {itemId = tostring(keyItemId), type = 0}
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_pKeySP, 60, nil, nil, nil, true)

    local keyPieceCount, keyPieceItemId = self.controller:getKeyPieceInfo()
    self.ui.m_pPieceCount:setString(tostring(keyPieceCount))

    local itemData = {itemId = tostring(keyPieceItemId), type = 0}
	LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_pPieceSP, 60, nil, nil, nil, true)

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

    self:createCircleNotice()
    self:refreshData()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pOpenOneBtn, getLang("176825", 1))

    self:initChestAnim()
end

function BattlePassChestNew:onEnter()
    registerScriptObserver(self, self.refreshData, MSG_REFREASH_TOOL_DATA)
    registerScriptObserver(self, self.refreshData, PAYMENT_COMMAND_RETURN)
    -- registerScriptObserver(self, self.onGetChestOpenData,"BattlePassBoxViewNew.getBoxRwd")
    gNotifierCenter:listen("BattlePassBoxViewNew.getBoxRwd", self.onGetChestOpenData, self)
end

function BattlePassChestNew:onExit()
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    gNotifierCenter:ignore("BattlePassBoxViewNew.getBoxRwd", self.onGetChestOpenData, self)
end

function BattlePassChestNew:onAvatarClicked()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.activity.BattlePassNew.BattlePassAvatarPreView"):create()
	PopupViewController:addPopupView(view)
end

function BattlePassChestNew:refreshData()
    local keyCount = self.controller:getKeyInfo()
    self.ui.m_pKeyCount:setString(tostring(keyCount))

    local keyPieceCount = self.controller:getKeyPieceInfo()
    self.ui.m_pPieceCount:setString(tostring(keyPieceCount))

    local chestCount = self.controller:getChestCount()
    self.ui.m_pTip1:setString(getLang("660046", chestCount))

    local count = math.min(keyCount, chestCount)
    if count == 0 or count > 10 then
        count = 10
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pOpenTenBtn, getLang("176825", count))
end

function BattlePassChestNew:initChestAnim()
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
    local json = _rootPath.."dresource/shilianbaoxiang.json"
    local atlas = _rootPath.."dresource/sk_57753_Spine.atlas"
    local chest = IFSkeletonAnimation:call("create", json, atlas)
    self.ui.m_pChestNode:addChild(chest)
    self.chestAni = chest
end

function BattlePassChestNew:createCircleNotice()
    local noticeTbl = self.controller.history
    local parent = self.ui.m_pHistoryNode
	local len = #noticeTbl
    self.ui.m_nodeMore:setVisible(len > maxShowNum)
	if len == 0 then return end
	
	self.realShowNum = maxShowNum + 1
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
	if len > maxShowNum then
		---开启滚动
		self.topIndex = 0
		local sequence = cc.Sequence:create(utils.getDelayAction(1, function()
			self:runNoticeAction(noticeTbl,noticeCellList)
		end ))
		local action = cc.RepeatForever:create(sequence)
		node:runAction(action)
	end
end

function BattlePassChestNew:runNoticeAction(noticeTbl,noticeCellList)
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

function BattlePassChestNew:onClickBtnBack()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:closeSelf()
end

function BattlePassChestNew:onPreviewClicked()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.activity.battlepass6.BattlePassBoxPreViewNew").create()
	PopupViewController:addPopupView(view)
end

-- 点击购买宝箱
function BattlePassChestNew:onAddChestClicked(pSender, event)
	if pSender ~= nil then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	end
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.controller.goodsArr[1])
	if view then
		PopupViewController:call("addPopupView", view)
	else
		--660073=宝箱已售罄，快去参与活动吧！
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("660073"))
	end
end

-- 点击购买钥匙
function BattlePassChestNew:onAddKeyClicked(pSender, event)
	if pSender ~= nil then
		SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	end
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.controller.goodsArr[2])
	if view then
		PopupViewController:call("addPopupView", view)
	else
		-- 664014=钥匙已售罄，请通过活动获取
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("664014"))
	end
end

-- 合成钥匙
function BattlePassChestNew:onSynthetizeKeyClicked()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.activity.battlepass6.BattlePassItemComposeNew"):create()
	if view then
		PopupViewController:call("addPopupView", view)
	end
end

-- 打开一个宝箱
function BattlePassChestNew:onOpenOneClicked()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:openChest(1)
end

-- 批量打开宝箱
function BattlePassChestNew:onOpenTenClicked()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local keyCount = self.controller:getKeyInfo()
    local chestCount = self.controller:getChestCount()
    local count = math.min(keyCount, chestCount)
    if count == 0 or count > 10 then
        count = 10
    end
    self:openChest(count)
end

function BattlePassChestNew:onBtnMore()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if table.isNilOrEmpty(self.controller.history) then
		CCCommonUtilsForLua:call("flyHint", "", "",getLang('9461478'))
		return
	end
	local view = Drequire("game.activity.battlepass6.BattlePassNoticeView"):create(self.controller.history)
	PopupViewController:addPopupView(view)
end

function BattlePassChestNew:openChest(count)
    local keyCount = self.controller:getKeyInfo()
    local chestCount = self.controller:getChestCount()
    
    if count > keyCount then
        -- 钥匙不够
        self:onAddKeyClicked()
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100165")) --E100165=道具数量不足
    elseif count > chestCount then
        -- 宝箱不够
        self:onAddChestClicked()
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100165")) --E100165=道具数量不足
    else
        self.ui.m_pOpenOneBtn:setEnabled(false)
        self.ui.m_pOpenTenBtn:setEnabled(false)
        self.controller:reqOpenChest(count)
    end
end

function BattlePassChestNew:onGetChestOpenData(tbl)
    self.chestAni:setAnimation(0, "box_open", false)
    local delay = cc.DelayTime:create(3)
    local cb = cc.CallFunc:create(function()
        self:popupChestOpenData(tbl)
    end)
    self:runAction(cc.Sequence:create(delay, cb))   
end

function BattlePassChestNew:popupChestOpenData(tbl)
    self.ui.m_pOpenOneBtn:setEnabled(true)
    self.ui.m_pOpenTenBtn:setEnabled(true)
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

return BattlePassChestNew