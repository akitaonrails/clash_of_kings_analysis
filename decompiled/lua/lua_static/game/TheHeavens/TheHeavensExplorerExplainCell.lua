-- 天空之境探索收益说明cell
local TheHeavensExplorerExplainCell = class("TheHeavensExplorerExplainCell",
    function()
        return cc.Layer:create()
    end
)

TheHeavensExplorerExplainCell.__index = TheHeavensExplorerExplainCell

function TheHeavensExplorerExplainCell:create()
    local ret = TheHeavensExplorerExplainCell.new()
	Drequire("game.TheHeavens.TheHeavensExplorerExplainCell_ui"):create(ret)
	if ret:initView() then
		return ret
    end
    return nil
end

function TheHeavensExplorerExplainCell:initView()
    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
    return true
end

function TheHeavensExplorerExplainCell:refreshCell(data, idx)
    self.ui.m_lbl1:setString(getLang("102272", data.level))

    self:getRewardData(data)
    self:setRewardIcon()
end

function TheHeavensExplorerExplainCell:getRewardData(data)
    self.rwdData = {}
    local itemArr = string.split(data.itemTotal, ";")
    for k, v in ipairs(itemArr) do
        local rw = self.thCtrl:getCanChooseItem(v, data.level)
        table.insert( self.rwdData, #self.rwdData+1, rw)
    end
end

function TheHeavensExplorerExplainCell:setRewardIcon()
    self.ui.m_listNode:removeAllChildren()
    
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
    local total = #self.rwdData
    for k,v in pairs(self.rwdData or {}) do
        local itemId = v.itemid
        local num = v.num
        local type = 0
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

function TheHeavensExplorerExplainCell:onEnter()
  
end

function TheHeavensExplorerExplainCell:onExit()
    
end

return TheHeavensExplorerExplainCell
