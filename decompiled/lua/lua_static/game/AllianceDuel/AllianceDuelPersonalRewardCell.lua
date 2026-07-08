-- 个人贡献奖励列表
local AllianceDuelPersonalRewardCell = class("AllianceDuelPersonalRewardCell", cc.TableViewCell)

function AllianceDuelPersonalRewardCell:create()
    local cell = AllianceDuelPersonalRewardCell.new()
    Drequire("game.AllianceDuel.AllianceDuelPersonalRewardCell_ui"):create(cell, 0)
    return cell
end

function AllianceDuelPersonalRewardCell:refreshCell(info, idx)
    self.info = info
    self.idx = idx
    self.rewardId = self.info.rewardId
    -- self.rewardId = "249319"
    self.ui.m_titleLabel1:setString(getLang("623910", tostring(self.info.score)))

    self:setRewardIcon()
end

function AllianceDuelPersonalRewardCell:getRewardDetailBack(param)
	if param then
		local rewardId = param:getCString()
		if rewardId == "" or self.rewardId ~= rewardId then return end
		self:setRewardIcon()
	end
end

function AllianceDuelPersonalRewardCell:onEnter()
	local function onGetRwdDetailBack(param) self:getRewardDetailBack(param) end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
end

function AllianceDuelPersonalRewardCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function AllianceDuelPersonalRewardCell:setRewardIcon()
    self.ui.m_listNode:removeAllChildren()
    local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
    local rwdData = arrayToLuaTable(rwd)
    local count = #rwdData
	if count == 0 then
		GlobalData:call("checkAndRequestRewardData", self.rewardId)
	end
    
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

    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode:addChild(scrollView)

    local dis_x = 45
    local dis_y = 40
    local total = #rwdData
    for k,v in pairs(rwdData or {}) do
        local itemId = v.value.id
        local num = v.value.num
        local type = v.type
        local node = createGoodsIcon(itemId,num,type)        
        scrollView:addChild(node)
        node:setPositionX(dis_x)
        node:setScale(0.7)
        node:setPositionY(dis_y)
        dis_x = dis_x + 75   
    end

    scrollView:setContentSize(cc.size(dis_x, viewSize.height))
    scrollView:setContentOffset(cc.p(0, 0))
end

return AllianceDuelPersonalRewardCell