--@author: mm
--@date: 2017-01-12

--pre decl
--local Drequire = Drequire
--local Dprint = Dprint

--local math = math
--local table = table
--local string = string
--local WorldResourceType = WorldResourceType
--local CCLoadSprite = CCLoadSprite
--local UIComponent = UIComponent
--local CCDirector = CCDirector
--local SoundController = SoundController
--local performWithDelay = performWithDelay

--anim. this is not cool.
Sacrifice_Lua_AM = Sacrifice_Lua_AM or {}
ccb["Sacrifice_Lua_AM"] = Sacrifice_Lua_AM

--class
local DropSacrificeAnim = class("DropSacrificeAnim",
    function()
        -- return cc.LayerColor:create(cc.c4b(255,0,0,255))
        return cc.Layer:create()
    end
)

--fields
DropSacrificeAnim.m_dropSprs = nil --CCSafeObject<CCArray> 
DropSacrificeAnim.m_dropNodes = nil --CCSafeObject<CCArray> 

DropSacrificeAnim.m_show_10_Nodes = nil --CCSafeObject<CCArray> 
DropSacrificeAnim.m_show_10_Node = nil --CCSafeObject<CCNode> 

DropSacrificeAnim.musicName = nil --string
DropSacrificeAnim.m_type = 0 --int 
DropSacrificeAnim.m_hintType = 0 --int 

--这些是从ccb中获得的node，assign并不能直接从self中获得，需要去ccbreader里折腾，暂时否决。
DropSacrificeAnim.m_container = nil

DropSacrificeAnim.m_dropNode10_1_1 = nil
DropSacrificeAnim.m_dropNode10_1_2 = nil
DropSacrificeAnim.m_dropNode10_1_3 = nil
DropSacrificeAnim.m_dropNode10_2_4 = nil
DropSacrificeAnim.m_dropNode10_2_5 = nil
DropSacrificeAnim.m_dropNode10_2_6 = nil
DropSacrificeAnim.m_dropNode10_5_7 = nil
DropSacrificeAnim.m_dropNode10_5_8 = nil
DropSacrificeAnim.m_dropNode10_5_9 = nil
DropSacrificeAnim.m_dropNode10_5_10 = nil
DropSacrificeAnim.m_dropNode10_11 = nil
DropSacrificeAnim.m_dropNode10_12 = nil
DropSacrificeAnim.m_dropNode10_13 = nil
DropSacrificeAnim.m_dropNode10_14 = nil
DropSacrificeAnim.m_dropNode10_15 = nil
DropSacrificeAnim.m_dropNode10_16 = nil
DropSacrificeAnim.m_dropNode10_17 = nil
DropSacrificeAnim.m_dropNode10_18 = nil
DropSacrificeAnim.m_dropNode10_19 = nil

--在的ccbi中，以下这些fields并没有实体，但是在OnAssign函数里，却进行了奇怪的复制，那么这是要干什么呢？冷冻之。
DropSacrificeAnim.m_show_1_Nodes = nil --CCSafeObject<CCArray> 
DropSacrificeAnim.m_show_2_Nodes = nil --CCSafeObject<CCArray> 
DropSacrificeAnim.m_show_5_Nodes = nil --CCSafeObject<CCArray> 

DropSacrificeAnim.m_show_1_Node = nil --CCSafeObject<CCNode> 
DropSacrificeAnim.m_show_2_Node = nil --CCSafeObject<CCNode> 
DropSacrificeAnim.m_show_5_Node = nil --CCSafeObject<CCNode> 

--functions
function DropSacrificeAnim:create(type, hintType) -- SacrificeCell-int
    local view = DropSacrificeAnim.new()
    if view:initView(type, hintType) == false then
        return nil
    end
    return view
end

function DropSacrificeAnim:initView(type, hintType)
--//    if(hintType==1){
--//        self.m_dropNodes =self.m_show_1_Nodes
--//    }elseif(hintType==2){
--//        self.m_dropNodes =self.m_show_2_Nodes
--//    }elseif(hintType==5){
--//        self.m_dropNodes =self.m_show_5_Nodes
--//    }elseif(hintType==10){
--//        self.m_dropNodes =self.m_show_10_Nodes
--//    }

    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/Sacrifice_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("SacrificePopUpView loadccb error")
        return false
    else
        Dprint("SacrificePopUpView loadccb done")
    end
    self.ccbNode = nodeccb
    self:addChild(nodeccb)

    self.m_type = type
    self.m_hintType = hintType

    --获取各类动画元素。
    self.m_show_1_Nodes = {} -- CCArray:create()
    self.m_show_2_Nodes = {} -- CCArray:create()
    self.m_show_5_Nodes = {} -- CCArray:create()
    self.m_show_10_Nodes = {} -- CCArray:create()
    self.m_dropSprs = {} -- CCArray:create()
    self.m_container = {}
    self.m_dropNodes = self.m_show_10_Nodes
    self:assignMember()

    --动画管理器!
    self.am = ccb["Sacrifice_Lua_AM"]["mAnimationManager"]
    
    local picName = ""
    self.musicName = ""
    local sprCnt = 5
    local dt = 0.1
    if (self.m_type == WorldResourceType.Wood) then
        picName = "The-fountain_icon1.png"
        sprCnt = 7
        self.musicName = Music_Sfx_city_harvest_wood
        dt = 0.05
    elseif (self.m_type == WorldResourceType.Food) then
        picName = "The-fountain_icon2.png"
        self.musicName = Music_Sfx_city_harvest_farm
    elseif (self.m_type == WorldResourceType.Stone) then
        picName = "The-fountain_icon4.png"
        self.musicName = Music_Sfx_city_harvest_mithril
    elseif (self.m_type == WorldResourceType.Iron) then
        picName = "The-fountain_icon3.png"
        self.musicName = Music_Sfx_city_harvest_iron
    elseif(self.m_type == WorldResourceType.Silver) then
        picName = "The-fountain_icon5.png"
        self.musicName = Music_Sfx_city_harvest_mithril
    end

    if (picName == "") then
        return true
    end
    
    -- for (int i=0 i<self.m_dropNodes:count() i++) do
    for i = 1, #self.m_dropNodes, 1 do
        local curNode = self.m_dropNodes[i]
--//        auto pic = CCSprite:create()
--//        CCCommonUtils:makeEffectSpr(pic, picName, sprCnt, dt, i%sprCnt)
--//        CCCommonUtils:setSpriteMaxSize(pic, 70, true)
        local pic = CCLoadSprite:createSprite(picName)
        table.insert(self.m_dropSprs, pic)
        pic:setScale(0.5)
        curNode:addChild(pic)
    end

    Dprint("DropSacrificeAnim:initView type=", self.m_type, ", hintType=", self.m_hintType, ", picName=", picName, ", musicName=", self.musicName, ", #dropNodes=", table.nums(self.m_dropNodes), ", #m_show_10_Nodes=", table.nums(self.m_show_10_Nodes), ", #self.m_dropSprs=", table.nums(self.m_dropSprs))

    registerNodeEventHandler(self)
    
    return true
end

function DropSacrificeAnim:assignMember()
    --OMG
    self.m_container = {}

    self.m_container["m_dropNode10_1_1"] = self.m_dropNode10_1_1
    self.m_container["m_dropNode10_1_2"] = self.m_dropNode10_1_2
    self.m_container["m_dropNode10_1_3"] = self.m_dropNode10_1_3
    self.m_container["m_dropNode10_2_4"] = self.m_dropNode10_2_4
    self.m_container["m_dropNode10_2_5"] = self.m_dropNode10_2_5
    self.m_container["m_dropNode10_2_6"] = self.m_dropNode10_2_6
    self.m_container["m_dropNode10_5_7"] = self.m_dropNode10_5_7
    self.m_container["m_dropNode10_5_8"] = self.m_dropNode10_5_8
    self.m_container["m_dropNode10_5_9"] = self.m_dropNode10_5_9
    self.m_container["m_dropNode10_5_10"] = self.m_dropNode10_5_10
    self.m_container["m_dropNode10_11"] = self.m_dropNode10_11
    self.m_container["m_dropNode10_12"] = self.m_dropNode10_12
    self.m_container["m_dropNode10_13"] = self.m_dropNode10_13
    self.m_container["m_dropNode10_14"] = self.m_dropNode10_14
    self.m_container["m_dropNode10_15"] = self.m_dropNode10_15
    self.m_container["m_dropNode10_16"] = self.m_dropNode10_16
    self.m_container["m_dropNode10_17"] = self.m_dropNode10_17
    self.m_container["m_dropNode10_18"] = self.m_dropNode10_18
    self.m_container["m_dropNode10_19"] = self.m_dropNode10_19

    --给10特征的奇葩元素赋值！这里pNode只是为了好看，其实该值不一定是啥。
    for key, pNode in pairs(self.m_container) do
        if type(key) == "string" then
            -- Dprint("hello key=", key, ", pNode=", pNode)
            -- if string.find(k, "m_dropNode10_") then
                pNode:removeAllChildren()
                if( (self.m_hintType==1 or self.m_hintType==2 or self.m_hintType==5) and string.find(key, "m_dropNode10_1_") ~= nil ) then
                    table.insert(self.m_show_10_Nodes, pNode)
                elseif( (self.m_hintType==2 or self.m_hintType==5) and string.find(key, "m_dropNode10_2_") ~= nil ) then
                    table.insert(self.m_show_10_Nodes, pNode)
                elseif (self.m_hintType==5 and string.find(key, "m_dropNode10_5_") ~= nil) then
                    table.insert(self.m_show_10_Nodes, pNode)
                elseif (self.m_hintType==10) then
                    table.insert(self.m_show_10_Nodes, pNode)
                end
            -- end
        end
    end
    -- Dprint("hehehehehehhe #show!=", table.nums(self.m_show_10_Nodes))
end

function DropSacrificeAnim:onEnter()
    -- CCNode:onEnter()

    local function laFunc()
        self:onPlayEnd()
    end
    self.am:setAnimationCompletedCallback(laFunc)

    local timeLine = ""
    if(self.m_hintType==1) then
        timeLine="x1"
    elseif(self.m_hintType==2) then
        timeLine="x2"
    elseif(self.m_hintType==5) then
        timeLine="x5"
    elseif(self.m_hintType==10) then
        timeLine="x10"
    else
        return
    end
    self.am:runAnimationsForSequenceNamed(timeLine)
    local function laFunc2()
        self:onPlayMusic()
    end
    --the below code means this?
    performWithDelay(self, laFunc2, 0.2)
    -- this:schedule(schedule_selector(DropSacrificeAnim:onPlayMusic), 0.2, 0, 0)
end

function DropSacrificeAnim:onExit()
    -- CCNode:onExit()
end

function DropSacrificeAnim:onPlayEnd()
    Dprint("DropSacrificeAnim:onPlayEnd() m_type=", self.m_type)
    local node = UIComponent:call("getInstance") --Layer*
    local p = nil
    local p2 = cc.p(0, 0)
    local director = CCDirector:sharedDirector()
    if (self.m_type == WorldResourceType.Wood) then
        local m_woodIcon = node:getProperty("m_woodIcon")
        p = cc.p(m_woodIcon:getPosition())
        p = director:convertToGL(p)
        p2 = m_woodIcon:getParent():convertToWorldSpace(p)
    elseif (self.m_type == WorldResourceType.Food) then
        local m_foodIcon = node:getProperty("m_foodIcon") 
        p = cc.p(m_foodIcon:getPosition())
        p = director:convertToGL(p)
        p2 = m_foodIcon:getParent():convertToWorldSpace(p)
    elseif (self.m_type == WorldResourceType.Stone) then
        local m_stoneIcon = node:getProperty("m_stoneIcon")
        p = cc.p(m_stoneIcon:getPosition())
        p = director:convertToGL(p)
        p2 = m_stoneIcon:getParent():convertToWorldSpace(p)
    elseif (self.m_type == WorldResourceType.Iron) then
        local m_ironIcon = node:getProperty("m_ironIcon")
        p = cc.p(m_ironIcon:getPosition())
        p = director:convertToGL(p)
        p2 = m_ironIcon:getParent():convertToWorldSpace(p)
    else
        for i = 1, #self.m_dropSprs, 1 do
            local spr = self.m_dropSprs[i] --Sprite*
            if (spr ~= nil) then
                local delay = cc.DelayTime:create(0.25)
                spr:runAction(cc.Sequence:create(delay, cc.FadeOut:create(0.25)))
            end
        end
        local function laFunc()
            self:onDelete()
        end
        performWithDelay(self, laFunc, 0.5)
        return
    end

    local function laFunc()
        self:onPlayFlyEnd()
    end
    local funcall = cc.CallFunc:create(laFunc)
    local count = #self.m_dropSprs
    for i = 1 ,count, 1 do
        local spr = self.m_dropSprs[i]
        if spr ~= nil then
            local m_endpoint = spr:getParent():convertToNodeSpace(p2)
            local moveToAction = cc.MoveTo:create(0.5 / count * i, m_endpoint)
            local delay = cc.DelayTime:create(0.25)
--//--//            spr:runAction(cc.FadeOut:create(0.2))
--//            cc.Sequence* action  =cc.Sequence:create(moveToAction,NULL)
            spr:runAction(cc.Sequence:create(delay, moveToAction, cc.FadeOut:create(0.2), funcall))
        end
    end
    local function laFunc2()
        self:onDelete()
    end
    performWithDelay(self, laFunc2, 1)
end

function DropSacrificeAnim:onPlayFlyEnd()
    UIComponent:call("getInstance"):call("playIconByType", self.m_type)
end

function DropSacrificeAnim:onPlayMusic(_time)
    Dprint("DropSacrificeAnim:onPlayMusic musicName =", self.musicName)
    if (self.musicName ~= "") then
        SoundController:call("sharedSound"):call("playEffects", self.musicName)
    end
end

function DropSacrificeAnim:onDelete(_time)
    self.m_dropSprs = nil
    self:removeFromParent()
    --//this:delayRemoved(true)
end

return DropSacrificeAnim




