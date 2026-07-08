local Lua_GoldAdCommonFirstView = class("Lua_GoldAdCommonFirstView",
	function()
        return cc.Layer:create() 
	end
)
Lua_GoldAdCommonFirstView.__index = Lua_GoldAdCommonFirstView

local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
local itemCellSize = cc.size(40, 40)
function Lua_GoldAdCommonFirstView:ctor(params)
    self.showCustomInfo = false
    self.showPopupWhenTouched = true        --点击按钮后是否显示弹出窗口
    self.showInfoCallbackFunc = nil         --点击按钮后显示信息的回调函数
    local  proxy = cc.CCBProxy:create()
    local ccbiUrl = "ccbi/Lua_GoldAdCommonFirst.ccbi"
    local  node  = CCBReaderLoad(ccbiUrl, proxy, self)
    if(nil == node) then
        return
    end

    self:addChild(node)
    self.ccbNode = node

    local par1 = ParticleController:call("createParticle", "Rose_3")
    self.m_parNode:addChild(par1)
    local par2 = ParticleController:call("createParticle", "VIPGlow_3")
    self.m_parNode:addChild(par2)

    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(true)
    self.m_infoNode:setVisible(false)
    self.customWidth = 500
    self.customHeight = 170
	return self
end

function Lua_GoldAdCommonFirstView:onTouchBegan(x, y)
    -- dump(" Lua_GoldAdCommonFirstView:onTouchBegan ~~~~~ ")
    self.touchMoved = true
    if touchInside(self.m_touchNode, x, y) then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        self:showInfo(true)
        return true
    end

    return false
end

function Lua_GoldAdCommonFirstView:onTouchMoved(x, y)
    -- dump(" Lua_GoldAdCommonFirstView:onTouchMoved ~~~~~ ")
    if not self.touchMoved then
        if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
            self.touchMoved = true
            self:showInfo(false)
        else

        end
    end
end

function Lua_GoldAdCommonFirstView:onTouchEnded(x, y)
    -- dump(" Lua_GoldAdCommonFirstView:onTouchEnded ~~~~~ ")
    self:showInfo(false)
end

function Lua_GoldAdCommonFirstView:showInfo(beShow)
    if self.showInfoCallbackFunc then 
        self.showInfoCallbackFunc(beShow)
    end

    if not self.showPopupWhenTouched then 
        return 
    end

    self.m_infoNode:setVisible(beShow)

    if beShow and self.showCustomInfo and self.customInfoStr then 
        self.m_infoLabel:setString(self.customInfoStr)
        self.m_9Sprite1:setContentSize(cc.size(self.customWidth, self.customHeight))
        self.m_infoLabel:setDimensions(self.customWidth - 40, 0);
        return 
    end

    -- 设置数据
    if beShow then
        self.m_infoLabel:setString(getLang("9401182"))
        local size = self.m_infoLabel:getContentSize()
        
        local posY = self.m_infoLabel:getPositionY() - size.height - 10
        self.m_listNode:setPositionY(posY)
        self.m_listNode:removeAllChildren()
        local rewardKey = CCCommonUtilsForLua:getPropById("99036", "k1")
        local tbl = string.split(rewardKey, "|")
        local height = 0
        for i, data in pairs(tbl) do
            local tmp = string.split(data, ";")
            local itemData = {type = 0}
            itemData.itemId = tmp[1]
            itemData.num = tonumber(tmp[2])
            dump(itemData, "item data is: ")
            local node = self:createRewardItemCell(itemData)
            self.m_listNode:addChild(node)
            node:setPositionY(0 - i*(itemCellSize.height+10))
        end
        height = 0 - posY + #tbl*(itemCellSize.height+10) + 40
        self.m_9Sprite1:setContentSize(cc.size(500, height))
    end
end

function Lua_GoldAdCommonFirstView:createRewardItemCell(itemData)
    local baseNode = cc.Node:create()
    baseNode:setContentSize(cc.size(460, itemCellSize.height))
    local startX = 20
    local halfItemSizeWidth = 30
    -- 物品框
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    local halfHeight = itemCellSize.height*0.5
    itemkuang:setPosition(cc.p(startX, halfHeight))
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, itemCellSize.width+6, true)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    iconNode:setPosition(cc.p(startX, halfHeight))

    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    nameLabel:setColor(cc.c3b(251, 235, 187))
    nameLabel:setPosition(cc.p(startX + itemCellSize.width, halfHeight))
    nameLabel:setAnchorPoint(cc.p(0, 0.5))
    baseNode:addChild(nameLabel)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(251, 235, 187))
    numLabel:setAnchorPoint(cc.p(0, 0.5))
    baseNode:addChild(numLabel)

    -- local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, itemCellSize.width, nameLabel, numLabel)
    numLabel:setPosition(cc.p(nameLabel:getPositionX() + nameLabel:getContentSize().width, halfHeight))

    return baseNode
end

function Lua_GoldAdCommonFirstView:setInfoNodePos( x, y )
    if self.m_infoNode then 
        self.m_infoNode:setPosition(ccp(x,y))
    end
end

function Lua_GoldAdCommonFirstView:showOldBtnIcon(show)
    if self.m_spriteBg1 then 
        self.m_spriteBg1:setVisible(show)
    end
    if self.m_spriteBg2 then 
        self.m_spriteBg2:setVisible(show)
    end
end

function Lua_GoldAdCommonFirstView:showOldBtnIconByNum(spritNum, show)
    if spritNum then 
        if spritNum == 1 then --按钮的背景
            if self.m_spriteBg1 then 
                self.m_spriteBg1:setVisible(show)
            end
        elseif spritNum == 2 then --按钮的前景
            if self.m_spriteBg2 then 
                self.m_spriteBg2:setVisible(show)
            end
        end
    end
end

function Lua_GoldAdCommonFirstView:setNewBtnBgIcon(spr)
    if spr and self.m_nodeNewIcon then
        local sprTag = 9191
        self.m_nodeNewIcon:removeChildByTag(sprTag) 
        self.m_nodeNewIcon:addChild(spr, sprTag)
    end
end

function Lua_GoldAdCommonFirstView:setCustomLableInfo(strInfo)
    self.showCustomInfo = true
    self.customInfoStr = strInfo
end

function Lua_GoldAdCommonFirstView:setCustomBgSize(width, height)
    self.customWidth = width
    self.customHeight = height
end

function Lua_GoldAdCommonFirstView:setShowPopupWhenTouched(showPopup)
    self.showPopupWhenTouched = showPopup
end

function Lua_GoldAdCommonFirstView:setShowInfoCallbackFunc(callbackFunc)
    self.showInfoCallbackFunc = callbackFunc
end


return Lua_GoldAdCommonFirstView














