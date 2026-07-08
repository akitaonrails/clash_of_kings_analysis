--@author: mm
--@date: 2017-01-11

--pre decl
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local math = math
-- local WorldResourceType = WorldResourceType
-- local GlobalData = GlobalData
-- local ToolController = ToolController
-- local FunBuildController = FunBuildController
-- local SceneController = SceneController
-- local GameController = GameController
-- local isTouchInside = isTouchInside
-- local PopupViewController = PopupViewController
local CCCommonUtils = CCCommonUtilsForLua

--const
local Sacrifice_Cell_Height = 230
local LEVEL_TIP = 5

--class
local SacrificeOneCell = class("SacrificeOneCell",
    function()
        -- return cc.LayerColor:create(cc.c4b(255,0,0,255))
        return cc.Layer:create()
    end
)

--fields
SacrificeOneCell.m_graySpr = nil --CCSafeObject<CCScale9Sprite>
SacrificeOneCell.m_hintBG = nil --CCSafeObject<CCScale9Sprite>
SacrificeOneCell.m_picNode = nil --CCSafeObject<CCNode>
SacrificeOneCell.m_openNode = nil --CCSafeObject<CCNode>
SacrificeOneCell.m_totalNode = nil --CCSafeObject<CCNode>

SacrificeOneCell.m_closeDesText = nil --CCSafeObject<CCLabelIF>
SacrificeOneCell.m_clickText = nil --CCSafeObject<CCLabelIF>
SacrificeOneCell.m_costNumText = nil --CCSafeObject<CCLabelIF>
SacrificeOneCell.m_costNumTextFree = nil --CCSafeObject<CCLabelIF>
SacrificeOneCell.m_getNumText = nil --CCSafeObject<CCLabelIF>
SacrificeOneCell.m_layerColor = nil --CCSafeObject<CCLayerColor>
SacrificeOneCell.m_goldSpr = nil --CCSafeObject<CCSprite>

SacrificeOneCell.m_touchPoint = cc.p(0, 0) --CCPoint
SacrificeOneCell.m_type = 0 --int
-- SacrificeOneCell.m_waitInterface = nil --CCSafeObject<WaitInterface>

--functions
function SacrificeOneCell:create(type, multiple, fortuneColor) -- SacrificeOneCell-int
    local view = SacrificeOneCell.new()
    if view:initView(type, multiple, fortuneColor) == false then
        return nil
    end
    return view
end

function SacrificeOneCell:initView(type, multiple, fortuneColor)
    self.m_type = type
    self.multiple = multiple or 1
    self.fortuneColor = fortuneColor or 0

    local proxy = cc.CCBProxy:create()
    local ccbiURL = "SacrificeCell_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("SacrificeOneCell loadccb error")
        return false
    else
        Dprint("SacrificeOneCell loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)

    self:setContentSize(cc.size(290, Sacrifice_Cell_Height))
    self:setData(self.m_type)

    registerNodeEventHandler(self)
    registerTouchHandler(self)

    return true
end

function SacrificeOneCell:onEnter()
    self:setTouchEnabled(true)
    require("game.sacrifice.SacrificeMgr").getInstance():getViewEvent():add(self.onBuyCloseEvent, self)
end

function SacrificeOneCell:onExit()
    self:setTouchEnabled(false)
    require("game.sacrifice.SacrificeMgr").getInstance():getViewEvent():remove(self.onBuyCloseEvent, self)
end

function SacrificeOneCell:setData(type)
    GameController:call("getInstance"):call("removeWaitInterface")
    -- if self.m_waitInterface ~= nil then
    --     self.m_waitInterface:call("remove")
    --     self.m_waitInterface = nil
    -- end

    self.m_type = type
    self.m_clickText:setString(_lang("102323"))
    
    local info = GlobalData:call("shared"):getProperty("sacrificeInfo")
    local gold = 0
    local picPath = ""
    local fbc = FunBuildController:call("getInstance")
    local mlv = fbc:call("getMainCityLv")

    local resNum = 0
    if self.m_type == WorldResourceType.Wood then
        resNum = info:getProperty("wood")
        self.m_getNumText:setString(CC_CMDITOA(resNum))
        gold = info:getProperty("goldwood")
        picPath="The-fountain_icon1.png"
    elseif self.m_type == WorldResourceType.Stone then
        resNum = info:getProperty("silver")
        self.m_getNumText:setString(CC_CMDITOA(resNum))
        gold = info:getProperty("goldsilver")
        picPath="The-fountain_icon4.png"
        local building_base_k4 = fbc:getProperty("building_base_k4")
        if (mlv>=building_base_k4) then
            self.m_openNode:setVisible(true)
            self.m_closeDesText:setVisible(false)
        else
            self.m_openNode:setVisible(false)
            self.m_closeDesText:setVisible(true)
            self.m_closeDesText:setString(_lang_1("102299", CC_ITOA(building_base_k4)))
        end
    elseif self.m_type == WorldResourceType.Iron then
        resNum = info:getProperty("iron")
        self.m_getNumText:setString(CC_CMDITOA(resNum))
        gold = info:getProperty("goldiron")
        picPath="The-fountain_icon3.png"
        local building_base_k3 = fbc:getProperty("building_base_k3")
        if (mlv>=building_base_k3) then
            self.m_openNode:setVisible(true)
            self.m_closeDesText:setVisible(false)
        else
            self.m_openNode:setVisible(false)
            self.m_closeDesText:setVisible(true)
            self.m_closeDesText:setString(_lang_1("102299", CC_ITOA(building_base_k3)))
        end
    elseif self.m_type == WorldResourceType.Food then
        resNum = info:getProperty("food")
        self.m_getNumText:setString(CC_CMDITOA(resNum))
        gold = info:getProperty("goldfood")
        picPath="The-fountain_icon2.png"
    elseif self.m_type == WorldResourceType.Silver then
        resNum = info:getProperty("steel")
        self.m_getNumText:setString(CC_CMDITOA(resNum))
        gold = info:getProperty("goldsteel")
        picPath="The-fountain_icon5.png"
    end
    self.m_costNumText:setString(_lang("102326")..gold)
    
    if self.multiple > 1 then
        self.m_multiText:setString("X" .. tostring(self.multiple))
        self.m_multiText:setVisible(true)

        local color = getRGBByQuality(atoi(self.fortuneColor) + 1)
        self.m_multiText:setColor(color)

        self.m_getNumText:setPositionY(24)
        self.m_multiText:setPositionY(24)
        self.m_getNumText:setSystemFontSize(24)

        local params = {}
        params.lbl=self.m_getNumText
        params.showType=2
        params.value=CC_CMDITOA(resNum*self.multiple)
        params.txtClr=cc.c3b(239,191,98)
        params.fontSize = 24
        setLabelReduceX(params)
    else
        self.m_getNumText:setPositionY(12)
        self.m_getNumText:setSystemFontSize(36)
        self.m_multiText:setVisible(false)
    end

    
    -- Dprint("SacrificeOneCell:setData 2")

    if (info:call("canFreePray")) then
        self.m_costNumText:setVisible(false)
        self.m_goldSpr:setVisible(false)
        self.m_costNumTextFree:setVisible(true)
        self.m_costNumTextFree:setString(_lang("102324"))--//免费许愿
    else
        self.m_costNumText:setVisible(true)
        self.m_goldSpr:setVisible(true)
        self.m_costNumTextFree:setVisible(false)
    end
    self.m_picNode:removeAllChildren()
    local pic = CCLoadSprite:createSprite(picPath)

    CCCommonUtilsForLua:setSpriteMaxSize(pic, 70, true)
    if (CCCommonUtils:isIosAndroidPad()) then
    --//        pic:setScale(2)
    end

    self.m_picNode:addChild(pic)

     
    if GlobalDataCtr.checkIsGreenServer() and CCCommonUtilsForLua:isFunOpenByKey("switch_new_res") and ( self.m_type == WorldResourceType.Wood or 
    self.m_type == WorldResourceType.Stone or self.m_type == WorldResourceType.Iron or 
    self.m_type == WorldResourceType.Food )then 
        local spr = CCLoadSprite:call("createSprite","ui_safe_res.png")
        spr:setAnchorPoint(ccp(0.5, 0.5))
        spr:setScale(0.6)
        spr:setPosition(cc.p(25,-25))
        self.m_picNode:addChild(spr);
    end

    if (info:call("canPray") == false or (not self.m_openNode:isVisible())) then
        self.m_graySpr:setVisible(true)
    else
        self.m_graySpr:setVisible(false)
    end
    self.m_layerColor:setVisible(false)
    if (info:getProperty("isFirstFree")==1) then
        local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
        local lFood = resourceInfo:getProperty("lFood")
        local lWood = resourceInfo:getProperty("lWood")
        if (self.m_type==WorldResourceType.Wood) then
            if (lFood>lWood) then
                self.m_layerColor:setVisible(true)
                self:playScaleAction()
            end
        elseif (self.m_type==WorldResourceType.Food) then
            if(lFood<=lWood) then
                self.m_layerColor:setVisible(true)
                self:playScaleAction()
            end
        end
    end

    -- Dprint("SacrificeOneCell:setData 3")
end

function SacrificeOneCell:playScaleAction()
    local action1 = cc.FadeTo:create(0.5, 0)
    local action2 = cc.FadeTo:create(0.5,180)
    -- local action3 = cc.ScaleTo:create(0.2,0.95)
    -- local action4 = cc.ScaleTo:create(0.2,1.0)
    local action = cc.Sequence:create(action1, action2)
    local repeatAction = cc.RepeatForever:create(action)
    self.m_layerColor:runAction(repeatAction)
end

function SacrificeOneCell:onTouchBegan(x, y)
    local layer = SceneController:call("getInstance"):call("getCurrentLayerByLevel", LEVEL_TIP)
    if (layer ~= nil) then
        local flyHit = layer:getChildByTag(19999)
        if (flyHit ~= nil) then
            flyHit:stopAllActions()
            flyHit:removeFromParentAndCleanup()
            PopupViewController:call("getInstance"):call("removePopFlyHint", flyHit)
        end
    end
    
    self.m_touchPoint = cc.p(x, y)
    local info = GlobalData:call("shared"):getProperty("sacrificeInfo")
    if ( info:call("canPray") == false or (not info:getProperty("isDataReturn")) ) then
        return false
    end

    if (isTouchInside(self.m_hintBG, x, y) and self.m_openNode:isVisible()) then
        self.m_totalNode:stopAllActions()
        self.m_totalNode:setScale(1.2)
        return true
    end
    
    return false
end

function SacrificeOneCell:onTouchMoved(x, y)
end

function SacrificeOneCell:onTouchEnded(x, y)
    self.m_totalNode:setScale(1)
    self.m_totalNode:stopAllActions()
    if math.abs(self.m_touchPoint.y - y) > 10 then
        return
    end

    local info = GlobalData:call("shared"):getProperty("sacrificeInfo") --SacrificeInfo
    if (info:call("canPray") == false) then
        return
    end
    local gold =0
    if(self.m_type==WorldResourceType.Wood) then
        gold = info:getProperty("goldwood")
    elseif(self.m_type==WorldResourceType.Stone) then
        gold = info:getProperty("goldsilver")
    elseif(self.m_type==WorldResourceType.Iron) then
        gold = info:getProperty("goldiron")
    elseif(self.m_type==WorldResourceType.Food) then
        gold = info:getProperty("goldfood")
    elseif(self.m_type == WorldResourceType.Silver) then
        gold = info:getProperty("goldsteel")
    end

    if(info:call("canFreePray")) then
        gold = 0
        self:buyPray()
    else
        if(info:call("getLeftFreeCount")==0) then
            -- // 200031 祝福道具
            -- // 如果有祝福道具 需要提示玩家使用祝福道具
            local m_toolInfos = ToolController:call("getInstance"):getProperty("m_toolInfos")
            local it = m_toolInfos[200031]
            local buyType = self.m_type
            local function laFunc()
                -- self:buyPray()
                require("game.sacrifice.SacrificeMgr").getInstance():getViewEvent():emit(buyType)
            end
            if (it ~= nil and it:call("getCNT") > 0) then
                -- if_function<void()> fun =IF_LAMBDA_Arg0((Ref*)NULL, [](){
                --     PopupViewController:getInstance():addPopupView(ToolNumSelectView:create(200031), false)
                -- })
                --这里使用了c级调用。
                local function fun()
                    local dict = CCDictionary:create()
                    dict:setObject(CCString:create("ToolNumSelectView"), "name")
                    dict:setObject(CCString:create("200031"), "itemId")
                    LuaController:call("openPopViewInLua", dict)
                    -- PopupViewController:addPopupView(ToolNumSelectView:create(200031), false)
                end
                local func = cc.CallFunc:create(fun)
                local _dialog = YesNoDialog:call("show", _lang("102544")
                                                 , cc.CallFunc:create(laFunc)
                                                 , gold
                                                 , true
                                                 , func
                                                 )
                _dialog:call("showCancelButton")
                _dialog:call("setYesButtonTitle", "")
                _dialog:call("setNoButtonTitle", _lang("137701"))
                _dialog:call("setNoButtonSprite", "Common666_butten_cheng_zhong.png")
                --TODO: 这里对yesnodialog的操作就很尴尬了！
                local m_btnText = _dialog:getProperty("m_btnText")
                local m_goldNum = _dialog:getProperty("m_goldNum")
                local m_goldIcon = _dialog:getProperty("m_goldIcon")
                local m_btnOk = _dialog:getProperty("m_btnOk")
                m_btnText:setVisible(true)
                m_btnText:call("setString",_lang("102148")) --labelif should use call not colon
                m_btnText:setPositionX(m_btnOk:getPositionX())
                m_goldNum:setPositionX(m_btnOk:getPositionX())
                m_goldIcon:setPositionX(m_goldNum:getPositionX() - 20)
            else
                YesNoDialog:call("showButtonAndGold",_lang("102329"), cc.CallFunc:create(laFunc), _lang("102148"), gold)
            end
        else
            self:buyPray()
        end
    end
end

function SacrificeOneCell:onBuyCloseEvent(buyType)
    -- dump(buyType, "SacrificeOneCell:onBuyCloseEvent ~~~~buyType is:`")
    if self.m_type == buyType then
        self:buyPray()
    end
end
function SacrificeOneCell:buyPray()
    local info = GlobalData:call("shared"):getProperty("sacrificeInfo")
    local num = 0
    local gold =0
    if (self.m_type == WorldResourceType.Wood) then
        num = info:getProperty("wood")
        gold = info:getProperty("goldwood")
    elseif(self.m_type == WorldResourceType.Stone) then
        num = info:getProperty("silver")
        gold = info:getProperty("goldsilver")
    elseif(self.m_type == WorldResourceType.Iron) then
        num = info:getProperty("iron")
        gold = info:getProperty("goldiron")
    elseif(self.m_type == WorldResourceType.Food) then
        num = info:getProperty("food")
        gold = info:getProperty("goldfood")
    elseif(self.m_type == WorldResourceType.Silver) then
        num = info:getProperty("steel")
        gold = info:getProperty("goldsteel")
    end
 
    if(info:call("canFreePray") == true) then
        gold=0
    end
    if (gold > GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")) then
        YesNoDialog:call("gotoPayTips")
        return
    end
    --self.m_waitInterface = 
    GameController:call("getInstance"):call("showWaitInterface", self.m_hintBG)
    info:setProperty("isDataReturn", false)
    local SacrificeBuyCommand = Drequire("game.command.SacrificeBuyCommand")
    local cmd = SacrificeBuyCommand:create(self.m_type, gold, num)
    cmd:sendAndRelease()

    --AdjustII:PrayResource
    local param = {type=self.m_type, gold=gold, amount=num}
    sendAdjustStatistic("PrayResource", param)
end

return SacrificeOneCell


