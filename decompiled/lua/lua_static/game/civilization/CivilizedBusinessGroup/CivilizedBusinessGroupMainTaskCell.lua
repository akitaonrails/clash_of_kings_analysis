local CivilizedBusinessGroupMainTaskCell = class("CivilizedBusinessGroupMainTaskCell",
	function()
		return cc.Layer:create()
	end
)

-- 品质对应的背景颜色
local bg_config = {
    {"hui_tiao.png", "hui_jiao.png"},
    {"lv_tiao.png", "lv_jiao.png"},
    {"lan_tiao.png", "lan_jiao.png"},
    {"zi_tiao.png", "zi_jiao.png"},
    {"huang_tiao.png", "huang_jiao.png"},
    {"he_tiao.png", "he_jiao.png"},
}

function CivilizedBusinessGroupMainTaskCell:create(idx)
	local cell = CivilizedBusinessGroupMainTaskCell.new()
    Drequire("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupMainTaskCell_ui"):create(cell)
    
    self.cbgCtrl = require("game.civilization.CivilizedBusinessGroup.CivilizedBusinessGroupController").getInstance()

	local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return cell:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return cell:onTouchMoved(x, y)  
        else  
            return cell:onTouchEnded(x, y)  
        end
    end
    cell:setTouchEnabled(true)
    cell:registerScriptTouchHandler(onTouch)
	cell:setSwallowsTouches(false)
	
	return cell
end

function CivilizedBusinessGroupMainTaskCell:refreshCell(info, idx)
    self.info = info
    self.idx = idx
    self.ui.m_title:setString(getLang(self.info.name))
    self.ui.m_taskDes:setString(getLang(self.info.text, self.info.totalTime))
    local quality = tonumber(self.info.quality) or 1
    local cf1 = CCLoadSprite:call("getSF",bg_config[quality][1])
    if nil ~= cf1 then
        self.ui.m_spr1:initWithSpriteFrame(cf1)
        self.ui.m_spr1:setContentSize(cc.size(486, 102))
    end
    local cf2 = CCLoadSprite:call("getSF",bg_config[quality][2])
    if nil ~= cf2 then
        self.ui.m_spr2:initWithSpriteFrame(cf2)
        self.ui.m_spr2:setAnchorPoint(ccp(1, 0.5))
    end

    self.rewardId = self.info.reward
    -- self.rewardId = "249319"
    self:setRewardIcon()
end

function CivilizedBusinessGroupMainTaskCell:onTouchBegan(x, y)
    self.m_touchPoint = cc.p(x, y)
    if (not isTouchInside(self.ui.m_bg, x, y))then 
        return false
    end

    if (self.ui.m_bg and isTouchInside(self.ui.m_bg, x, y)) then
        self:setScale(0.98)
        return true
    end
    return false
end

function CivilizedBusinessGroupMainTaskCell:onTouchMoved(x, y)
end

function CivilizedBusinessGroupMainTaskCell:onTouchEnded(x, y)
    self:setScale(1)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInside(self.ui.m_bg, x, y) then
        local function confirm()
			self.cbgCtrl:requestStartTask(self.info.id)
		end
		YesNoDialog:show(_lang("624230"), confirm)
    end
end

function CivilizedBusinessGroupMainTaskCell:getRewardDetailBack(param)
	if param then
		local rewardId = param:getCString()
		if rewardId == "" or self.rewardId ~= rewardId then return end
		self:setRewardIcon()
	end
end

function CivilizedBusinessGroupMainTaskCell:onEnter()
	local function onGetRwdDetailBack(param) self:getRewardDetailBack(param) end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")
end

function CivilizedBusinessGroupMainTaskCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function CivilizedBusinessGroupMainTaskCell:setRewardIcon()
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

    local dis_x = 30
    local dis_y = 25
    for k,v in pairs(rwdData or {}) do
        local itemId = v.value.id
        local num = v.value.num
        local type = v.type
        local node = createGoodsIcon(itemId,num,type)        
        scrollView:addChild(node)
        node:setPositionX(dis_x)
        node:setScale(0.5)
        node:setPositionY(dis_y)
        dis_x = dis_x + 55   
    end

    scrollView:setContentSize(cc.size(dis_x, viewSize.height))
    scrollView:setContentOffset(cc.p(0, 0))
end

return CivilizedBusinessGroupMainTaskCell