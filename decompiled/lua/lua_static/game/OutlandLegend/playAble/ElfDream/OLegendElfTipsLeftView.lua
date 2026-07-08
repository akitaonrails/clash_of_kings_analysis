--月光弹窗

local OLegendElfTipsLeftView = class("OLegendElfTipsLeftView", cc.Layer)

local HeadCell =  class("HeadCell", cc.Layer)

local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_ElfMoonController = require("game.OutlandLegend.playAble.ElfMoon.OLegendElfMoonController").getInstance()
local OL_ElfDreamController = require("game.OutlandLegend.playAble.ElfDream.OLegendElfDreamController").getInstance()

function OLegendElfTipsLeftView:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "OLegend_MoonDream_face")
    
    local view = OLegendElfTipsLeftView.new()
    Drequire("game.OutlandLegend.playAble.ElfDream.OLegendElfTipsLeftView_ui"):create(view, 0)
	if view:initView(data) == false then
		return nil
	end
  	return view
end

function OLegendElfTipsLeftView:initView(data)
    self.moonConfig = OL_PlayAbleController:getPlayAbleModle():getOLegendMoonConfig()
    self.moonModle = require('game.OutlandLegend.playAble.ElfMoon.OLegendElfMoonModule'):create()
    if self.ui.m_pClippingRectangleNode then
		tolua.cast(self.ui.m_pClippingRectangleNode, "cc.ClippingRectangleNode")
	end
    self.ui.m_proBaseValue:setString(getLang("102205",100))
    self.ui.m_pLabelTitle:setString(getLang("52903929"))
    self.ui.m_upTitle:setString(getLang("52903947"))

    local strValue = getLang("52903932")
    local ts = cc.size(480,460)
    local tcolor = cc.c3b(188,188,188)
    local fs = 18
    local resLabel = utils.getExtendClass("adaptLabelTTF").create(strValue,ts,{tcolor,fs})
    self.ui.m_lableNode:addChild(resLabel)

    self.ui.m_btnUpgread:setVisible(not data.isDream)
    self.ui.m_pDreamLabel:setVisible(data.isDream)
    if data.isDream then
        OL_ElfMoonController.dreamMaxEnergy = OL_ElfDreamController.dreamMaxEnergy
        OL_ElfMoonController.dreamEnergy = OL_ElfDreamController.dreamEnergy
    end
    self:initSpine()
    self:initCostItem()
    self:refreshProView()
    return true
end

function OLegendElfTipsLeftView:initSpine()

    self.upgradeAnim = utils.createSpine("sk_oLegendElfMoon_proUpgrade","","sk_oLegendElfMoon_proUpgrade")
    if self.upgradeAnim then
        self.ui.m_upgradeSpine:addChild(self.upgradeAnim)
        self.ui.m_upgradeSpine:setVisible(false)
    end
    -- OL_ElfMoonController.dreamMaxEnergy = 140
    -- OL_ElfMoonController.dreamEnergy = 130
    -- local proMaxHeight = self.ui.m_pClippingRectangleNode:getContentSize().height
    -- local currPhase = (OL_ElfMoonController.dreamEnergy / OL_ElfMoonController.dreamMaxEnergy) or 0
    -- local scale = tonumber(string.format("%.2f",math.min(1,currPhase)))
    -- local proLight = utils.createSpine("sk_oLegendElfMoon_proLight","animation","sk_oLegendElfMoon_proLight")
	-- if proLight then
	-- 	self.ui.m_topSpineNode:addChild(proLight)
    --     self.ui.m_topSpineNode:setPosition(0, (scale * proMaxHeight) - (proMaxHeight / 2))
	-- end
    
    -- local proMax = utils.createSpine("sk_oLegendElfMoon_proFull","animation","sk_oLegendElfMoon_proFull")
	-- if proMax then
	-- 	self.ui.m_maxSpineNode:addChild(proMax)
	-- end

end

function OLegendElfTipsLeftView:initCostItem()
    self.ui.m_pNodeItem:removeAllChildren()
    local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.moonConfig.upgradeItemid)
    local nowLevel = self.moonModle:getUpgradeLevel()
    local levelData = self.moonConfig.upgradeItem[nowLevel]
    local tbl  = {}
    if data then
        tbl = {itemId = data.info.itemId,type = 9, num = data.info.count} 
    else
        tbl = {itemId = self.moonConfig.upgradeItemid,type = 9, num =0}
    end
    LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_pNodeItem,100, nil,self.ui.m_pLabelNum, nil, true)
    self.isCanUpgrade = tonumber(tbl.num)  >= levelData.consume
    self.ui.m_numLabel:setString(tbl.num .. "/" .. levelData.consume)
    self.ui.m_numLabel:setColor(self.isCanUpgrade and cc.c3b(255,255,255) or cc.c3b(213,43,43))
end

-- 刷新进度条
function OLegendElfTipsLeftView:refreshProView()
    local rect = self.ui.m_pClippingRectangleNode:getClippingRegion()
	local height = rect.height 
    local proMaxHeight = self.ui.m_pClippingRectangleNode:getContentSize().height
    local currPhase = (OL_ElfMoonController.dreamEnergy / OL_ElfMoonController.dreamMaxEnergy) or 0

    local scale = tonumber(string.format("%.2f",math.min(1,currPhase)))  
    local rect = self.ui.m_pClippingRectangleNode:getClippingRegion()
    rect.height  = proMaxHeight * scale
    self.ui.m_pClippingRectangleNode:setClippingRegion(rect) 

    local proPosition = math.ceil(proMaxHeight / OL_ElfMoonController.dreamMaxEnergy * 100) - proMaxHeight / 2
    self.ui.m_baseProNode:setPositionY(proPosition)

    self.ui.m_pLabelPro:setString(getLang("102205",OL_ElfMoonController.dreamEnergy))
    self.ui.m_proMaxValue:setString(getLang("102205",OL_ElfMoonController.dreamMaxEnergy))
    self.ui.m_pLabelNow:setString(getLang("102205",OL_ElfMoonController.dreamMaxEnergy))

    local nextLevel = self.moonModle:getUpgradeLevel()
    local nextProMax = self.moonConfig.upgradeMax[nextLevel]
    self.ui.m_pLabelNext:setString(getLang("102205",nextProMax))
    
     
    if nextProMax == OL_ElfMoonController.dreamMaxEnergy then
        self.ui.m_btnUpgread:setVisible(false)
        self.ui.m_pNodeUp:setVisible(false)
        self.ui.m_iconTouchBg:setVisible(false)
        self.ui.m_pDreamLabel:setVisible(false)
        self.ui.m_maxTextNode:setVisible(true)
        self.ui.m_pLabelUse:setString(getLang("52666031"))
        self.ui.m_pLabelMax:setString(getLang("102205",OL_ElfMoonController.dreamMaxEnergy))
        self.ui.m_maxLabel:setString("(MAX)")
       
    else
        -- self.ui.m_btnUpgread:setVisible(true)
        self.ui.m_pNodeUp:setVisible(true)
        self.ui.m_iconTouchBg:setVisible(true)
        self.ui.m_maxTextNode:setVisible(false)
        self.ui.m_pLabelUse:setString(getLang("102104"))
    end
    local isCanChange = (OL_ElfMoonController.dreamEnergy >= self.moonConfig.spineLimit) and true or false
    self.ui.m_pLabelPro:setColor(isCanChange and cc.c3b(18,195,38) or cc.c3b(213,43,43))
end

function OLegendElfTipsLeftView:updateView()
    local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.moonConfig.upgradeItemid)
    local tbl  = {}
    local count = 0
    if data then
        count = data.info.count
    end
    local nextLevel = self.moonModle:getUpgradeLevel()
    local levelData = self.moonConfig.upgradeItem[nextLevel]
    self.isCanUpgrade = tonumber(count)  >= levelData.consume
    self.ui.m_numLabel:setString(count .. "/" .. levelData.consume)
    self.ui.m_numLabel:setColor(self.isCanUpgrade and cc.c3b(255,255,255) or cc.c3b(213,43,43))

    if self.upgradeAnim then
        self.ui.m_upgradeSpine:setVisible(true)
        self.upgradeAnim:setAnimation(0, "animation", false)
        self.upgradeAnim:registerSpineEventHandler(function(event) 
            self.ui.m_upgradeSpine:setVisible(false)
        end, spEventType.SP_ANIMATION_COMPLETE)
    end
    self:refreshProView()
end

function OLegendElfTipsLeftView:onButtonUpgrade()
    if not self.isCanUpgrade then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
        return false
    end
    OL_ElfMoonController:upgradeEnergyLimit()
end

function OLegendElfTipsLeftView:onEnter()
    gNotifierCenter:listen("outlandLegend_upgrade_energy_limit", self.updateView, self)
      
end 

function OLegendElfTipsLeftView:onExit()
    gNotifierCenter:ignore("outlandLegend_upgrade_energy_limit", self.updateView, self)

end 

return OLegendElfTipsLeftView