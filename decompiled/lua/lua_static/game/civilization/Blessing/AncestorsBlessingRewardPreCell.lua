-- 先祖赐福奖励预览cell
local AncestorsBlessingRewardPreCell = class("AncestorsBlessingRewardPreCell", cc.TableViewCell)

function AncestorsBlessingRewardPreCell:create(data, idx, payed)
    local cell = AncestorsBlessingRewardPreCell.new()
    Drequire("game.civilization.Blessing.AncestorsBlessingRewardPreCell_ui"):create(cell, 0)
    if cell:initView(data, idx, payed) then
		return cell
    end
    return nil
end

function AncestorsBlessingRewardPreCell:initView(data, idx, payed)
    self.config = {
        "PlayerInsignia_stone.png",
        "PlayerInsignia_Silver.png",
        "PlayerInsignia_Gold.png",
    }
    self:setData(data, idx, payed)
    return true
end

function AncestorsBlessingRewardPreCell:setData(data, idx, payed)
    if idx > #self.config then return end
    self.ui.m_lbl1:setString(getLang(data.title))
    local sf = CCLoadSprite:call("getSF", self.config[idx])
    if sf then
        self.ui.m_spr1:setSpriteFrame(sf)
    end
    self.ui.m_spr1:setScale(60 / self.ui.m_spr1:getContentSize().height)
    if data.hideIcon then
        self.ui.m_spr1:setVisible(false)
    end
    self.ui.m_nodeReward:removeAllChildren()
    self.m_rewardData = {}
    for k, v in pairs(data.data or {}) do
        table.insert(self.m_rewardData, #self.m_rewardData+1, v)
    end
    self:setRewardIcon()

    if payed == false then 
        self.ui.m_buyBtn:setVisible(true) 
    else
        self.ui.m_buyBtn:setVisible(false) 
    end
end

function AncestorsBlessingRewardPreCell:onEnter()
	
end

function AncestorsBlessingRewardPreCell:onExit()
	
end

function AncestorsBlessingRewardPreCell:setRewardIcon()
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
        label1:call("setString",CC_CMDITOA(atoi(num)))
        label1:call("setFontSize",20)
        label1:setAnchorPoint(ccp(1,0))
        label1:setPosition(ccp(43,-45))
        node:addChild(label1)
        return node
    end

    local iconSize = 90
    local height =  math.ceil(#self.m_rewardData/5) * iconSize
    self.ui.m_node1:setPositionY(height)
    local dis_x = iconSize
    local dis_y = height - iconSize/2
    for k = 1, #self.m_rewardData do
        local v = self.m_rewardData[k]
        local itemId = v.value.id
        local num = v.value.num
        local type = v.type
        local node = createGoodsIcon(itemId,num,type)        
        self.ui.m_nodeReward:addChild(node)
        node:setPositionX(dis_x)
        node:setScale(0.8)
        node:setPositionY(dis_y)
        dis_x = dis_x + iconSize  
        if k % 5 == 0 then
            dis_x = iconSize
            dis_y = dis_y - iconSize
        end 
    end
end

function AncestorsBlessingRewardPreCell:onClickBuy()
    PopupViewController:call("removeLastPopupView")

    local view = Drequire("game.civilization.Blessing.AncestorsBlessingPayView").create()
    PopupViewController:addPopupView(view)
end

return AncestorsBlessingRewardPreCell