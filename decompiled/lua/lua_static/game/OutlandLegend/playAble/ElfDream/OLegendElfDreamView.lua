--异界梦境

local OLegendElfDreamView = class("OLegendElfDreamView", cc.Layer)
local HeadCell =  class("HeadCell", cc.Layer)

local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_ElfDreamController = require("game.OutlandLegend.playAble.ElfDream.OLegendElfDreamController").getInstance()
local OL_ElfMoonController = require("game.OutlandLegend.playAble.ElfMoon.OLegendElfMoonController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()

function OLegendElfDreamView:create()

   CCLoadSprite:call("loadDynamicResourceByName", "OLegend_Elf_face")
   CCLoadSprite:call("loadDynamicResourceByName", "OLegend_MoonDream_face")
   CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")

    local view = OLegendElfDreamView.new()
    Drequire("game.OutlandLegend.playAble.ElfDream.OLegendElfDreamView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function OLegendElfDreamView:initView()
    
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width,420))
    self.dreamConfig = OL_PlayAbleController:getPlayAbleModle():getOLegendDreamConfig()
    self.moonConfig = OL_PlayAbleController:getPlayAbleModle():getOLegendMoonConfig()
    self.mapModule = OL_MapController:getMapModule()
    self.moonModle = OL_ElfMoonController:getMoonModle()
    self.orgLeftPosX = self.ui.m_leftMonster:getPosition()
    self.orgRightPosX = self.ui.m_rightMonster:getPosition()

    if self.ui.m_pClippingRectangleNode then
		tolua.cast(self.ui.m_pClippingRectangleNode, "cc.ClippingRectangleNode")
	end
    self.ui.m_proBaseValue:setString(getLang("102205",100))
    self.ui.m_pLabelTitle:setString(getLang("52903929"))
    self.oldNum1,self.oldNum2 = 1,1
    self.ui.m_topTips:setString(getLang("52903933"))
    
    local enterSpine = utils.createSpine("sk_oLegendElfMoon_redEntry","animation","sk_oLegendElfMoon_redEntry")
	if enterSpine then
		self.ui.m_enterSpine:addChild(enterSpine)
	end
    self.isLocked = true
    self:refreshItemNums(self.dreamConfig.gen)
    self:updateView()
    return true
end

function OLegendElfDreamView:refreshItemNums(itemId)
    if self.dreamConfig.gen == itemId and self.dreamConfig.gen ~=  nil then 
        local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.dreamConfig.gen)
        if data and tonumber(data.info.count) > 0 then 
            self.isLocked = false
            self:refreshDreamStatus()
        end 
    end 
end 

function OLegendElfDreamView:updateView()
    self:refreshProView()
    self:refreshMonsterIcon()
    self:refreshMonsterNode()
    self:refreshDreamStatus()
end 

-- 刷新进度条
function OLegendElfDreamView:refreshProView()
    local rect = self.ui.m_pClippingRectangleNode:getClippingRegion()
	local height = rect.height 

    local proMaxHeight = self.ui.m_pClippingRectangleNode:getContentSize().height
    local currPhase = (OL_ElfDreamController.dreamEnergy / OL_ElfDreamController.dreamMaxEnergy) or 0

    local scale = tonumber(string.format("%.2f",math.min(1,currPhase)))  
    self.ui.m_proMaxValue:setString(getLang("102205",OL_ElfDreamController.dreamMaxEnergy))
    self.ui.m_pLabelPro:setString(getLang("102205",OL_ElfDreamController.dreamEnergy))

    local rect = self.ui.m_pClippingRectangleNode:getClippingRegion()
    rect.height  = proMaxHeight * scale
    self.ui.m_pClippingRectangleNode:setClippingRegion(rect) 

    local proPosition = math.ceil(proMaxHeight / OL_ElfDreamController.dreamMaxEnergy * 100) - proMaxHeight / 2
    self.ui.m_baseProNode:setPositionY(proPosition)

end 

function OLegendElfDreamView:refreshMonsterIcon()
    local num1,num2 = self:getShowGroup()
    local leftMonsterData = self.dreamConfig.leftMonsterInfo[num1]
    local rightMonsterData = self.dreamConfig.rightMonsterInfo[num2]
    local lememyData = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(leftMonsterData.monsterId)
    local rememyData = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(rightMonsterData.monsterId)
    
    local img_1 = #self.dreamConfig.leftMonsterInfo == num1 and "elfDream_monster_"..leftMonsterData.monsterId or lememyData.icon
    local adSprSF = CCLoadSprite:call("getSF", img_1 .. ".png")
    local imgScale = 1
    if adSprSF then
        imgScale = #self.dreamConfig.leftMonsterInfo == num1 and 1 or 1.3
        self.ui.m_leftHead:setScale(imgScale)
        self.ui.m_SpriteBgL:setVisible(not (#self.dreamConfig.leftMonsterInfo == num1))
        self.ui.m_leftIcon:setSpriteFrame(adSprSF)
    end
    img_1 =  #self.dreamConfig.rightMonsterInfo == num2 and "elfDream_monster_"..rightMonsterData.monsterId or rememyData.icon
    adSprSF = CCLoadSprite:call("getSF", img_1 .. ".png")
    if adSprSF then
        imgScale = #self.dreamConfig.rightMonsterInfo == num2 and 1 or 1.3
        self.ui.m_rightHead:setScale(imgScale)
        self.ui.m_pSpriteBgR:setVisible(not (#self.dreamConfig.rightMonsterInfo == num2))
        self.ui.m_rightIcon:setSpriteFrame(adSprSF)
    end
end

function OLegendElfDreamView:refreshMonsterNode()
    local num1,num2 = self:getShowGroup()
    local leftBoss,rightBoss = OL_ElfDreamController.leftMonsterInfo[#self.dreamConfig.leftMonsterInfo],OL_ElfDreamController.rightMonsterInfo[#self.dreamConfig.rightMonsterInfo]
    local leftMonsterData = self.dreamConfig.leftMonsterInfo[num1]
    local rightMonsterData = self.dreamConfig.rightMonsterInfo[num2]
    local leftInfo = OL_ElfDreamController.leftMonsterInfo[num1]
    local rightInfo = OL_ElfDreamController.rightMonsterInfo[num2]
    if not self.rightEnemys or not self.leftEnemys then
        self.leftEnemys = {}
        self.rightEnemys = {}
    end
    if tonumber(leftBoss.killNum) >= tonumber(leftBoss.targetNum) or tonumber(rightBoss.killNum) >= tonumber(rightBoss.targetNum) then
        self.isGoNext = true
    else
        self.isGoNext = false
    end
    
    local enemyArr = {}
    enemyArr.left = leftMonsterData
    enemyArr.right = rightMonsterData
    local leftNodeX = self.orgLeftPosX
    local rightNodeX = self.orgRightPosX
    for key, value in pairs(enemyArr) do
        local fixPosX = -(value.monsterNum * 25 + 65)
        if key == "left" then
            fixPosX = value.monsterNum < 4 and fixPosX or leftNodeX
            self.ui.m_leftMonster:setPositionX(fixPosX)
        else
            fixPosX = value.monsterNum < 4 and (270 - value.monsterNum * 25) or rightNodeX
            self.ui.m_rightMonster:setPositionX(fixPosX)
        end
        for index = 1 , value.monsterNum do
            if not self.leftEnemys[value.monsterId.."_"..index] or not self.rightEnemys[value.monsterId.."_"..index] then
                local enemyNode = HeadCell:create()
                local enemyData = {}
                enemyData.enemyNode = enemyNode
                enemyData.isFinish = false
            
                local fixPosY = index > 4 and -45 or 0
                if key == "left" then
                    self.leftEnemys[value.monsterId.."_"..index] = enemyData
                    self.ui.m_leftMonster:addChild(enemyNode)
                else
                    self.rightEnemys[value.monsterId.."_"..index] = enemyData
                    self.ui.m_rightMonster:addChild(enemyNode)
                end
                local x =  (index - 1) % 4 * 50 - 75
                enemyNode:setPosition(cc.p(x, fixPosY))
            end
            local data = key == "left" and leftInfo or rightInfo
            local node = key == "left" and self.leftEnemys or self.rightEnemys
            node[data.monsterId.."_"..index].enemyNode:refreshCell(data,index)
        end
    end
end 

function OLegendElfDreamView:refreshDreamStatus()
    if (self.isGoNext or OL_ElfDreamController.dreamEnergy == 0) and not self.isLocked then
        if self.isGoNext then
            self.ui.m_pLabelTTFBack:setString(getLang("52903944"))
        else
            self.ui.m_pLabelTTFBack:setString(getLang("52903949"))
        end
        self.ui.m_pNodeBack:setVisible(true)
    else 
        self.ui.m_pNodeBack:setVisible(false)
    end

    local isCanChange = (OL_ElfDreamController.dreamEnergy >= 100) and true or false
    self.ui.m_pLabelPro:setColor(isCanChange and cc.c3b(18,195,38) or cc.c3b(213,43,43))

    if not isCanChange and not self.isLocked then
        self.ui.m_enterSpine:setVisible(true)
    else
        self.ui.m_enterSpine:setVisible(false)
    end
    self.ui.m_pNodeNone:setVisible(self.isLocked)
end

function OLegendElfDreamView:getShowGroup()
    local left,right = #self.dreamConfig.leftMonsterInfo,#self.dreamConfig.rightMonsterInfo
    local leftInfo = OL_ElfDreamController.leftMonsterInfo
    local rightInfo = OL_ElfDreamController.rightMonsterInfo
    for key, value in pairs(leftInfo) do
        if tonumber(value.targetNum) > tonumber(value.killNum) then
            left = key
            break
        end
    end
    for key, value in pairs(rightInfo) do
        if tonumber(value.targetNum) > tonumber(value.killNum) then
            right = key
            break
        end
    end

    if self.oldNum1 ~= left or self.oldNum2 ~= right then
        self.ui.m_leftMonster:removeAllChildren()
        self.ui.m_rightMonster:removeAllChildren()
        self.enemys = {}
    end
    self.oldNum1,self.oldNum2 = left,right
    return left,right

end

function OLegendElfDreamView:getViewContentSize()
    return self:getContentSize()
end 

function OLegendElfDreamView:onButtonGo()
    if self.isLocked then
        return false
    end
    local mapData = self.mapModule:getMapPointConfigById("1013")
    local pointStr = mapData and getLang(mapData.area_name) or ""
    local function confirmFunc()
        gNotifierCenter:trigger("outlandLegend_force_change_point", {mPointId = "1013",inMini = true})
        OL_ElfDreamController.leftMonsterInfo = {}
        OL_ElfDreamController.rightMonsterInfo = {}
    end
    local dialog = YesNoDialog:show(getLang("52903586",pointStr), confirmFunc)
    dialog:call("showCancelButton")
end  

function OLegendElfDreamView:onButtonOpenTips()
    if self.isGoNext or OL_ElfDreamController.dreamEnergy == 0 then
        return false
    end
    local data = {type = 2,isDream = true}
    local view =  Drequire("game.OutlandLegend.playAble.ElfDream.OLegendElfTipsView"):create(data)
	PopupViewController:addPopupView(view)
end

function OLegendElfDreamView:onEnter()
    gNotifierCenter:listen("outlandLegend_fightEnd", self.updateView, self)
    gNotifierCenter:listen("outlandLegend_updateEquipment", self.updateView, self)
    gNotifierCenter:listen("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
end 

function OLegendElfDreamView:onExit()
    gNotifierCenter:ignore("outlandLegend_fightEnd", self.updateView, self)
    gNotifierCenter:ignore("outlandLegend_updateEquipment", self.updateView, self)
    gNotifierCenter:ignore("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
end 

---------------------HeadCell-----------------------
function HeadCell:create()
    local view = HeadCell:new()
    utils.getExtendClass("Template_ui"):create(view, "ElfMoorRoundHeadCell.ccbi", 0, nil, true, nil)
    if view:initView() then
        return view
    end

    return nil
end

function HeadCell:initView()
  
    registerTouchHandler(self)
    return true
end

function HeadCell:refreshCell(params,index)
    local isFinish = tonumber(params.killNum) >= index
    self.ui.m_imgZi:setVisible(params.displayGroup == "2")
    self.ui.m_imgHuang:setVisible(params.displayGroup == "1")
    if params.displayGroup == "2" then
        self.ui.m_imgZi:setVisible(not isFinish)
    else
        self.ui.m_imgHuang:setVisible(not isFinish)
    end
    self.ui.m_pSpriteFinish:setVisible(isFinish)
    -- CCCommonUtilsForLua:setSpriteGray(self.ui.m_pSpriteImg, isFinish)
end

function HeadCell:onTouchBegan(x, y)
    if (isTouchInside(self.ui.m_pSpriteBg, x, y)) then
        self.m_tp = ccp(x, y)
        self.m_tt = GlobalData:call("getTimeStamp")
        return true
    end
    return false
end

function HeadCell:onTouchEnded(x, y)
    if ccpDistance(self.m_tp, ccp(x, y)) > 10 then
        return
    end
    if self.m_tt - GlobalData:call("getTimeStamp") > 0 then
        return
    end
    OL_Controller:openMonsterDetailView(self.m_data.monsterId)
end

return OLegendElfDreamView