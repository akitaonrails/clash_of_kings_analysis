--封赏礼包CELL
local AllianceDuelKingGiftCell = class("AllianceDuelKingGiftCell", function()
    return cc.Layer:create()
end)

local CELLHEIGHT = 120
local CELLNUM = 4

function AllianceDuelKingGiftCell:create(idx)
    local cell = AllianceDuelKingGiftCell.new()
    Drequire("game.AllianceDuel.AllianceDuelKingGiftCell_ui"):create(cell, 0)
    return cell
end

function AllianceDuelKingGiftCell:refreshCell(info, idx)
    self.commonHeight = 160
    self.info = info
    self.ui.m_lblRewardTitle:setString(getLang(self.info.name))
    self.ui.m_lblNumDes:setString(getLang("164055", self.info.curNum .. "/" .. self.info.limitNum))
    self.ui.m_btnGiveReward:setEnabled(self.info.active == 1)
    self.rewardId = self.info.rewardId 
    -- self.rewardId = "249319"
    self.rwdData = {}
    self:getRewardData()
end

function AllianceDuelKingGiftCell:getCellHeight()
    return 510
end

function AllianceDuelKingGiftCell:getRewardData()
    local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
    self.rwdData = arrayToLuaTable(rwd)
    local count = #self.rwdData
	if count == 0 then
        GlobalData:call("checkAndRequestRewardData", self.rewardId)
    else
        self:setRewardIcon()
    end
end

function AllianceDuelKingGiftCell:setRewardIcon()
    self.ui.m_nodeTable:removeAllChildren()
    local function createGoodsIcon(itemId,num,type)        
        local node = cc.Node:create()
        local spr_bg = CCLoadSprite:createSprite("BG_zhuangbeikuang_bai.png")
        node:addChild(spr_bg)
        local goodsNode = cc.Node:create()
        node:addChild(goodsNode)
        local itemData = {}
        if tonumber(type) == RewardTypeConfig.R_EQUIP then
            itemData.type = 1 --装备
        elseif tonumber(type) == RewardTypeConfig.R_DRAGON_SKILL_ID then
            itemData.type = 2 --龙技能
        else
            itemData.type = 0 --道具
        end
		itemData.itemId = itemId
		itemData.desScale = 1
		itemData.num = num
        LibaoCommonFunc.createItemInfoShow(itemData, goodsNode, 92, nil, nil, num, true)
            
        local label_spr = CCLoadSprite:createSprite("frame_03.png")
        label_spr:setFlipX(true)   
        label_spr:setAnchorPoint(ccp(1,0))
        label_spr:setPosition(ccp(45,-45))
        CCCommonUtilsForLua:setSpriteMaxSize(label_spr, 110, false)
        node:addChild(label_spr)

        local label1 = CCLabelIF:call("create","")
        label1:call("setString",tostring(num))
        label1:call("setFontSize",20)
        label1:setAnchorPoint(ccp(1,0))
        label1:setPosition(ccp(43,-45))
        node:addChild(label1)
        return node
    end

    -- dump(self.rwdData, "self.rwdDataself.rwdData", 10)
    local dis_x = 80
    local dis_y = CELLHEIGHT + 295
    local total = #self.rwdData
    local index = 0
    for k,v in pairs(self.rwdData or {}) do
        if index % CELLNUM == 0 then
            dis_x = 80
            dis_y = dis_y - CELLHEIGHT 
        end
        index = index + 1
        local itemId = v.value.id
        local num = v.value.num
        local type = v.type
        local node = createGoodsIcon(itemId,num,type)        
        self.ui.m_nodeTable:addChild(node)
        node:setAnchorPoint(ccp(0, 0))
        node:setScale(1)
        node:setPositionX(dis_x)
        node:setPositionY(dis_y)
        dis_x = dis_x + CELLHEIGHT   
    end
end

function AllianceDuelKingGiftCell:getRewardDetailBack(param)
	if param then
		local rewardId = param:getCString()
		if rewardId == "" or self.rewardId ~= rewardId then return end
		self:getRewardData()
	end
end

function AllianceDuelKingGiftCell:onEnter()
	local function onGetRwdDetailBack(param) self:getRewardDetailBack(param) end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
end

function AllianceDuelKingGiftCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function AllianceDuelKingGiftCell:onClickGiveReward()
	local view = Drequire("game.AllianceDuel.AllianceDuelContributionRankView"):create({id = self.info.id})
	PopupViewController:addPopupView(view)
end

return AllianceDuelKingGiftCell