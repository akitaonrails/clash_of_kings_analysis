--月光

local OLegendElfMoonView = class("OLegendElfMoonView", cc.Layer)
local HeadCell =  class("HeadCell", cc.Layer)
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_ElfMoonController = require("game.OutlandLegend.playAble.ElfMoon.OLegendElfMoonController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()

function OLegendElfMoonView:create()

   CCLoadSprite:call("loadDynamicResourceByName", "OLegend_Elf_face")
   CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")

    local view = OLegendElfMoonView.new()
    Drequire("game.OutlandLegend.playAble.ElfMoon.OLegendElfMoonView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function OLegendElfMoonView:initView()
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width,420))
    self.moonConfig = OL_PlayAbleController:getPlayAbleModle():getOLegendMoonConfig()
    self.mapModule = OL_MapController:getMapModule()
    self.moonModle = OL_ElfMoonController:getMoonModle()
    if self.ui.m_pClippingRectangleNode then
		tolua.cast(self.ui.m_pClippingRectangleNode, "cc.ClippingRectangleNode")
	end
    self.ui.m_topTips:setString(getLang("52903930", self.moonConfig.energyLimit))

    self.ui.m_pNodeItem:removeAllChildren()
    local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.moonConfig.upgradeItemid)
    local tbl  = {}
    if data then 
        tbl = {itemId = data.info.itemId,type = 9, num = data.info.count}
    else
        tbl = {itemId = self.moonConfig.upgradeItemid,type = 9, num = 0}
    end
    LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_pNodeItem,48, nil,self.ui.m_pLabelNum, nil, true)
    self.ui.m_pNodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
    
    self.ui.m_proBaseValue:setString(getLang("102205",100))
    self.ui.m_pLabelTitle:setString(getLang("52903929"))

    self:initSpine()
    self:refreshProView()
    self:refreshUpItem() 
    return true
end

function OLegendElfMoonView:getViewContentSize()
    return self:getContentSize()
end 

function OLegendElfMoonView:initSpine()
    local proMaxHeight = self.ui.m_pClippingRectangleNode:getContentSize().height
    local currPhase = (OL_ElfMoonController.dreamEnergy / OL_ElfMoonController.dreamMaxEnergy) or 0
    local scale = tonumber(string.format("%.2f",math.min(1,currPhase)))
    local proLight = utils.createSpine("sk_oLegendElfMoon_proLight","animation","sk_oLegendElfMoon_proLight")
	if proLight then
		self.ui.m_topSpineNode:addChild(proLight)
        self.ui.m_topSpineNode:setPosition(0, (scale * proMaxHeight) - (proMaxHeight / 2))
	end
    
    local proMax = utils.createSpine("sk_oLegendElfMoon_proFull","animation","sk_oLegendElfMoon_proFull")
	if proMax then
		self.ui.m_maxSpineNode:addChild(proMax)
	end

    local enterSpine = utils.createSpine("sk_oLegendElfMoon_purpleEntry","animation","sk_oLegendElfMoon_purpleEntry")
	if enterSpine then
		self.ui.m_enterSpine:addChild(enterSpine)
	end
end

-- 刷新进度条
function OLegendElfMoonView:refreshProView()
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

    local isCanChange = (OL_ElfMoonController.dreamEnergy >= self.moonConfig.energyLimit) and true or false
    self.ui.m_pNodeNone:setVisible(not isCanChange)
    self.ui.m_btnChange:setEnabled(isCanChange)
    local showSpine = (OL_ElfMoonController.dreamEnergy >= self.moonConfig.spineLimit) and true or false
    self.ui.m_enterSpine:setVisible(showSpine)
    self.ui.m_pLabelPro:setColor(showSpine and cc.c3b(18,195,38) or cc.c3b(213,43,43))
    if scale > 0 and scale < 1 then
        self.ui.m_topSpineNode:setVisible(true)
        self.ui.m_maxSpineNode:setVisible(false)
    elseif scale == 1 then
        self.ui.m_topSpineNode:setVisible(false)
        self.ui.m_maxSpineNode:setVisible(true)
    else
        self.ui.m_topSpineNode:setVisible(false)
        self.ui.m_maxSpineNode:setVisible(false)
    end
    self.ui.m_topSpineNode:setPosition(0, (scale * proMaxHeight) - (proMaxHeight / 2))
end 

function OLegendElfMoonView:refreshUpItem()
    local nowLevel = self.moonModle:getUpgradeLevel()
    local data = OLegendItemController:getInstance():getItemModle():getItemById(self.moonConfig.upgradeItemid)
    local levelData = self.moonConfig.upgradeItem[nowLevel]
    local count = 0
    if data then
        count = data.info.count
    end
    
    self.ui.m_pLabelNum:setString(count)
    if tonumber(count) >= levelData.consume and OL_ElfMoonController.dreamMaxEnergy < self.moonConfig.upgradeMax[nowLevel] then
        self.ui.m_isCanUpgrade:setVisible(true)
    else
        self.ui.m_isCanUpgrade:setVisible(false)
    end
end

function OLegendElfMoonView:updateView()
    self:refreshProView()
    self:refreshUpItem()    
end 

function OLegendElfMoonView:onButtonGo()
     
    local mapData = self.mapModule:getMapPointConfigById("1014")
    local pointStr = mapData and getLang(mapData.area_name) or ""

    
    local function confirmFunc()
        
        gNotifierCenter:trigger("outlandLegend_force_change_point", {mPointId = "1014",inMini = true})
    end

    local dialog = YesNoDialog:show(getLang("52903586",pointStr), confirmFunc)
    dialog:call("showCancelButton")

end  

function OLegendElfMoonView:onButtonOpenTips()
    local data = {type = 1,isDream = false}
    local view =  Drequire("game.OutlandLegend.playAble.ElfDream.OLegendElfTipsView"):create(data)
	PopupViewController:addPopupView(view)
end

function OLegendElfMoonView:onEnter()
    
    gNotifierCenter:listen("outlandLegend_fightEnd", self.updateView, self)
    gNotifierCenter:listen("outlandLegend_upgrade_energy_limit", self.updateView, self)
    --- gNotifierCenter:listen("outlandLegend_updateEquipment", self.updateView, self)
end 
function OLegendElfMoonView:onExit()

      gNotifierCenter:ignore("outlandLegend_fightEnd", self.updateView, self)
      gNotifierCenter:ignore("outlandLegend_upgrade_energy_limit", self.updateView, self)
      --gNotifierCenter:ignore("outlandLegend_updateEquipment", self.updateView, self)
end 

function OLegendElfMoonView:openGhostsUpgradeView(type)

    local view =  Drequire("game.OutlandLegend.playAble.Ghosts.OLegendGhostsUpgradeView"):create({selectId = type})
	PopupViewController:addPopupView(view)

end 

return OLegendElfMoonView