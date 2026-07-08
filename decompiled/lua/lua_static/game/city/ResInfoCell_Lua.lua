--@author: mm
--@date: 2016-12-02

--pre decl
--local print = print
--local math = math
--local pairs = pairs
local loprint = function(...)
    -- print(...)
end
--local cc = cc
--local isTouchInside = isTouchInside
--local CC_CMDITOA = CC_CMDITOA 
local CC_ITOA = tostring
--local tonumber = tonumber
--local CCCommonUtilsForLua = CCCommonUtilsForLua
--local _lang = _lang
--local _lang_1 = _lang_1
--local _lang_2 = _lang_2
--local FunBuildController = FunBuildController
--local GlobalData = GlobalData
--local CCLoadSprite = CCLoadSprite
--local WorldResourceType = WorldResourceType

--const
local MSG_CITY_RESOURCES_UPDATE = "city_resources_update"
local FUN_BUILD_STONE = 412000
local FUN_BUILD_WOOD = 413000
local FUN_BUILD_IRON = 414000
local FUN_BUILD_FOOD = 415000

--class
local ResInfoCell = class("ResInfoCell",
    function()
        return cc.Layer:create()
    end
)

--fields
ResInfoCell.m_iconNode = nil --CCNode
    
ResInfoCell.m_info1Node = nil
ResInfoCell.m_info2Node = nil
-- //    CCSafeObject<CCNode> m_info3Node
-- //    CCSafeObject<CCNode> m_info4Node
    
ResInfoCell.m_mianNode = nil
ResInfoCell.m_lockNode = nil
ResInfoCell.m_touchNode = nil

ResInfoCell.m_info1TitleLabel = nil --CCLabelIF
ResInfoCell.m_info2TitleLabel = nil
ResInfoCell.m_info1Label = nil
ResInfoCell.m_info2Label = nil
ResInfoCell.m_info3Label = nil
ResInfoCell.m_info4Label = nil
ResInfoCell.m_info5Label = nil
ResInfoCell.m_lockNameLabel = nil
ResInfoCell.m_lockInfoLabel = nil
-- //    CCSafeObject<CCLabelIF> m_capLabel 
-- //    CCSafeObject<CCLabelIF> m_capNumLabel    
    
ResInfoCell.m_type = 0 --int
ResInfoCell.m_buildId = 0
ResInfoCell.m_curNum = 0
ResInfoCell.m_startY = 0

--functions
function ResInfoCell:create(type, buildId) -- ResInfoCell-int/int
    local view = ResInfoCell.new()
    Drequire("game.city.ResInfoCell_Lua_ui"):create(view, 0)
    if view:initView(type, buildId) == false then
        return nil
    end
    return view
end

function ResInfoCell:initView(type, buildId)
    local ret = true

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    --触控系列
    local function onTouch(eventType, x, y)  
        if eventType == "began" then
            return self:onTouchBegan(x, y)  
        -- elseif eventType == "moved" then  
        --     return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end

    self:registerScriptTouchHandler(onTouch)
    
    self.m_type = type
    self.m_buildId = buildId
    self.ui.m_iconNode:removeAllChildren()
    local picName = CCCommonUtilsForLua:call("getResourceIconByType", self.m_type) --string
    if (self.m_type == -1) then
        picName = "force_icon.png"
    end
    local pic = CCLoadSprite:call("createSprite", picName) --Sprite
    
    if (pic) then
        if(self.m_type == -1) then
            CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 90, true)
        else
            CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 80, true)
        end
        self.ui.m_iconNode:addChild(pic)
    end
    
    self:updateInfo(nil)
    return ret
end

function ResInfoCell:setTouchNode(touchNode) --V-CCNode*
    self.ui.m_touchNode = touchNode
end

function ResInfoCell:onEnter() 
    -- CCNode:onEnter()

    local t = self

    local updateInfoHandler = function () self:updateInfo() end
    local handler = t:registerHandler(updateInfoHandler)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_CITY_RESOURCES_UPDATE)

    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:setTouchEnabled(true)
   -- //CCDirector:sharedDirector():getTouchDispatcher():addTargetedDelegate(this, Touch_Popup_Item, true)
end

function ResInfoCell:onExit() 
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_CITY_RESOURCES_UPDATE)
    self:setTouchEnabled(false)
    -- CCNode:onExit()
end

function ResInfoCell:updateInfo(params) --V-obj*
-- //  -1表示兵力 0表示木头，1表示石头，2表示铁，3表示粮食
-- //    m_capNode:setVisible(false)
    local curNum = 0
    local curStorage = 0
    local outputPreHour = 0
    local add = 0
    local effectId = 0
    local plusAbsEffectId = 0 -- 加产量绝对值作用号
    self.ui.m_info1TitleLabel:setString("Wood Income")
    self.ui.m_info2TitleLabel:setString(_lang("102125"))
    self.ui.m_info3Label:setString("/h")
    self.ui.m_info5Label:setString("/h")
    local resName = CCCommonUtilsForLua:call("getResourceNameByType", self.m_type)
    self.ui.m_info1TitleLabel:setString(_lang_1("102134", resName)) --102134={0}产量
    self.ui.m_lockNameLabel:setString(resName)
    
    self.ui.m_lockNode:setVisible(false)
    self.ui.m_info2Node:setVisible(false)
    self.ui.m_info1Node:setVisible(true)
    local buildType = FUN_BUILD_WOOD
    local effectNum = 0.0
    if (self.m_type == WorldResourceType.Wood) then
        outputPreHour = FunBuildController:call("getInstance"):getProperty("oriWoodPreH")
        effectNum = CCCommonUtilsForLua:call("getEffectValueByNum", 50)
        add = outputPreHour*effectNum*1.0/100
        buildType = FUN_BUILD_WOOD
        effectId = 50
        plusAbsEffectId = 3105 -- 3105  城内木材产量增加定值
    elseif (self.m_type == WorldResourceType.Stone) then
        outputPreHour = FunBuildController:call("getInstance"):getProperty("StoneOutPreSed")*3600
        local mlv = FunBuildController:call("getInstance"):call("getMainCityLv")
        local fbc_building_base_k4 = FunBuildController:call("getInstance"):getProperty("building_base_k4")
        if mlv < fbc_building_base_k4 then
            self.ui.m_lockInfoLabel:setString(_lang_1("102299", CC_ITOA(fbc_building_base_k4)))
            self.ui.m_info1Node:setVisible(false)
            self.ui.m_lockNode:setVisible(true)
        else
            outputPreHour = FunBuildController:call("getInstance"):getProperty("oriStonePreH")
            effectNum = CCCommonUtilsForLua:call("getEffectValueByNum", 51)
            add = outputPreHour*effectNum*1.0/100
            effectId = 51
            plusAbsEffectId = 3107 -- 3107  城内秘银产量增加定值
        end
        buildType = FUN_BUILD_STONE
    elseif (self.m_type == WorldResourceType.Iron) then
        outputPreHour = FunBuildController:call("getInstance"):getProperty("IronOutPreSed")*3600
        local mlv = FunBuildController:call("getInstance"):call("getMainCityLv")
        local fbc_building_base_k3 = FunBuildController:call("getInstance"):getProperty("building_base_k3")
        if mlv < fbc_building_base_k3 then
            self.ui.m_lockInfoLabel:setString(_lang_1("102299", CC_ITOA(fbc_building_base_k3)))
            self.ui.m_info1Node:setVisible(false)
            self.ui.m_lockNode:setVisible(true)
        else 
            outputPreHour = FunBuildController:call("getInstance"):getProperty("oriIronPreH")
            effectNum = CCCommonUtilsForLua:call("getEffectValueByNum", 52)
            add = outputPreHour*effectNum*1.0/100
            effectId = 52
            plusAbsEffectId = 3106 -- 3106  城内铁矿产量增加定值
        end
        buildType = FUN_BUILD_IRON
    elseif (self.m_type == WorldResourceType.Food) then
        outputPreHour = FunBuildController:call("getInstance"):getProperty("oriFoodPreH")
        effectNum = CCCommonUtilsForLua:call("getEffectValueByNum", 53)
        add = outputPreHour*effectNum*1.0/100
        effectId = 53
        plusAbsEffectId = 3104 -- 3104  城内粮食产量增加定值
        
        local foodCost = -ArmyController:call("getInstance"):call("getTotalUpKeep")
        local foodCostItoa = CC_CMDITOA(foodCost)
        loprint("foodcost=", foodCost, "foodCostItoa=", foodCostItoa)
        self.ui.m_info4Label:setString(foodCostItoa)
        self.ui.m_info5Label:setPositionX(self.ui.m_info4Label:getPositionX()+self.ui.m_info4Label:getContentSize().width*self.ui.m_info4Label:getScaleX()) --getOriginScaleX
        
        self.ui.m_info2Node:setVisible(true)
        self.ui.m_info1Node:setPositionY(20)
        self.ui.m_info2Node:setPositionY(-20)
        
        buildType = FUN_BUILD_FOOD
    end
    
    local extensionFunOn = CCCommonUtilsForLua:isFunOpenByKey("building_new")
    
    if ( not self.ui.m_lockNode:isVisible() )  then
        -- map<int,FunBuildInfo>:iterator it
        -- it = FunBuildController:getInstance():curBuildsInfo:begin()
        local biMap = FunBuildController:call("getInstance"):getProperty("curBuildsInfo") --map<int, FunBuildInfo>
        loprint("biMap!!value=", biMap, "type=", type(biMap), ", len=", #biMap)
        
        -- for ( it != FunBuildController:getInstance():curBuildsInfo:end() it++)
        for k, v in pairs(biMap) do
            local v_type = v:getProperty("type")
            if (v_type == buildType) then
                local effectTime = v:getProperty("effectTime")
                local v_para = v:getProperty("para") --map<int, string>
                local gapTime = effectTime - GlobalData:call("shared"):call("getWorldTime")
                
                if (gapTime > 0 and effectTime > 0) then
                    local oriOneBuildOut = tonumber(v_para[1])
                    add = add + oriOneBuildOut*(1+effectNum*1.0/100)
                end
                
                -- //计算英雄驻守加成
                -- local outPut = tonumber(v_para[1])
                -- if (effectId ~= 0) then
                --     local v_uuid = v:getProperty("uuid")
                --     add = add + outPut * (1 + getHeroEffectValue(effectId, v_uuid)*1.0/100) -- CCCommonUtilsForLua:call("getHeroEffectValueByNum", effectId, v_uuid)
                -- end
                if plusAbsEffectId ~= 0 then 
                    add = add + CCCommonUtilsForLua:call("getEffectValueByNum", plusAbsEffectId)
                end
                if extensionFunOn then                            
                    add = add + DataController.ExtensionDataController:getResourceFieldValuesForLua(v:getProperty("uuid"),buildType)
                end
            end
        end
        
    end

    if (self.m_type == WorldResourceType.CivCrystal) then   --【Awen】文明堡垒-文明结晶
        outputPreHour = FunBuildController:call("getInstance"):getProperty("oriCivCrystalPreH")
        buildType = FUN_CIV_BUILD_CRYSTAL
        add = FunBuildController:call("getInstance"):call("getCivilizationCrystalOutPutAdd", outputPreHour, self.m_buildId, buildType) 
    elseif (self.m_type == WorldResourceType.CivStone) then     --【Awen】文明堡垒-科研石
        add = 0
        outputPreHour = FunBuildController:call("getInstance"):getProperty("oriCivStonePreH")
        buildType = FUN_CIV_BUILD_STONE
    elseif (self.m_type == WorldResourceType.CivIron) then      --【Awen】文明堡垒-精铁
        add = 0
        outputPreHour = FunBuildController:call("getInstance"):getProperty("oriCivIronPreH")
        buildType = FUN_CIV_BUILD_IRON
    end

    self.ui.m_info2Label:setString("")
    local temp = CC_CMDITOA(outputPreHour+add)
    -- loprint("cell outputPreHour=", outputPreHour, ", add=", add)
    -- loprint("cell temp =", temp, ", type=", type(temp))
    self.ui.m_info1Label:setString(CC_CMDITOA(outputPreHour+add))
    
    self.ui.m_info2Label:setPositionX(self.ui.m_info1Label:getPositionX()+self.ui.m_info1Label:getContentSize().width*self.ui.m_info1Label:getScaleX()) --getOriginScaleX
    self.ui.m_info3Label:setPositionX(self.ui.m_info2Label:getPositionX()+self.ui.m_info2Label:getContentSize().width*self.ui.m_info2Label:getScaleX()) --getOriginScaleX
end

function ResInfoCell:onTouchBegan(x, y)
    if (self.ui.m_touchNode and isTouchInside(self.ui.m_touchNode, x, y) and isTouchInside(self.ui.m_mianNode, x, y)) then
        self.m_startY = y
        return true
    end
    return false
end

function ResInfoCell:onTouchEnded(x, y)
    local endY = y
    if (math.abs(endY-self.m_startY) >= 20) then
        return
    end

    if(self.ui.m_lockNode:isVisible()) then
        return
    end

    self:openMainCityMoreView()
end

function ResInfoCell:onClickMoreBtn(pSender, pCCControlEvent)
    if (self.ui.m_lockNode:isVisible()) then
        return
    end
    self:openMainCityMoreView()
end

function ResInfoCell:openMainCityMoreView()
    local dict = CCDictionary:create()
    -- print("buildId,type = ", self.m_buildId, self.m_type)    
    dict:setObject(CCString:create("MainCityMoreView"), "name")
    dict:setObject(CCString:create(self.m_buildId), "m_buildId")
    dict:setObject(CCString:create(self.m_type), "m_type")
    LuaController:call("openPopViewInLua", dict)
end



return ResInfoCell

