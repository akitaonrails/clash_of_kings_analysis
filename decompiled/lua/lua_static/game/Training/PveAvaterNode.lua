
local PveAvaterNode = class("PveAvaterNode", 
	function() 
		return cc.Layer:create()
	end
)

PveAvaterNode.__index = PveMapNode
local PveController = require("game.Training.PveController")
local PveDataController = require("game.Training.PveDataController")
function PveAvaterNode:create(data,level)
	MyPrint("-------call PveAvaterNode:create -----")
	local view = PveAvaterNode.new()
	if view:initBase(data,level) == true then
		return view
	end
	return nil
end

function PveAvaterNode:initBase(data,level) 
    self.base_id = data.npcId
    self.m_level = level
    self.m_pos   = data.pos
    MyPrint("PveAvaterNode level =",self.m_level,"base_id",base_id)

    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/PveMapNode.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveMapNode loadccb error")
        return false
    end
    self:addChild(nodeccb)
    
    self.m_mainNode:setVisible(false)
    
    if self.base_id ~= nil and self.base_id ~= "-1" then 
        self:initAvater(self.base_id)
    end

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
     self:registerScriptHandler(onNodeEvent)
     -- self:addAttackAni()
    self:addNameToMap(data)
    return true
end

function PveAvaterNode:initAvater(base_id )
    local avaterName = CCCommonUtilsForLua:getPropByIdGroup("test_hero_spirit",base_id, "castle_appearance")
    local x =  CCCommonUtilsForLua:getPropByIdGroup("test_hero_spirit",base_id, "x") 
    local y =  CCCommonUtilsForLua:getPropByIdGroup("test_hero_spirit",base_id, "y") 
    self.type =CCCommonUtilsForLua:getPropByIdGroup("test_hero_spirit",base_id, "type") 
    dump(avaterName,"avaterName")
    self.avater_sp = CCLoadSprite:call("createSprite",avaterName)
    if self.avater_sp == nil then 
        MyPrint("load avater error")
        return  nil 
    end 
    local size = self.avater_sp:getContentSize()
    MyPrint("create npc avater x",x,"y",y)
    self:addChild(self.avater_sp)
    local xx = -tonumber(x) --* 50 * math.random(0,1)
    local yy = -tonumber(y) --* 100 * math.random(0,1)
    self:setPosition(cc.p(xx,yy))
    local npcdata = PveDataController:getInstance():getNpcDataBy(base_id)
    local fight_status = npcdata.failed
    local levelMax = PveDataController:getInstance().maxStage
    if  tonumber(fight_status) ==  1 and tonumber(self.type) == 0 then --只有NPC 添加🔥效果
        self:addFireNode()
    end
    if tonumber(self.type) == 1 then 
        self.avater_sp:setScale(0.5)
    end
end

function PveAvaterNode:addNameToMap( data)
    if self.avater_sp == nil then 
        return
    end
    local name = data.name
    local file = "shengdianBoard_03.png"
    local name_bg = CCLoadSprite:call("createSprite",file)
    self:addChild(name_bg,100)
    local size = self.avater_sp:getContentSize()
    name_bg:setPositionY(-110)
    name_bg:setScaleX(3)
    MyPrint("addNameToMap")
    local nameLabel = cc.Label:createWithSystemFont("", "Helvetica", 14, cc.size(0.0,0))
    nameLabel:setColor(cc.c3b(255, 220, 160))
    nameLabel:setString(getLang(name))
    -- name_bg:addChild(nameLabel)
    self:addChild(nameLabel,101)
    nameLabel:setPositionY(-110)
end

function PveAvaterNode:addAttackAni( dict )
 
    if self.ani ~= nil then 
        self.ani:removeFromParent()
        self.ani = nil 
        if  tonumber(self.type) == 0 then 
            self:addFireNode(dict)
        end
        return 
    end
    if dict == nil then
        MyPrint("addAttackAni dict is nil ")
        return 
    end
    local tmp = dictToLuaTable(dict)
    dump(tmp,"addAttackAni")
     MyPrint("PveAvaterNode:addAttackAni 1",self.base_id)
    local pos     = tmp.XXindex
    local army    = tmp.army
    local queueId = tmp.queueId
    local stage   = tmp.level
    if tostring(pos) ~= tostring(self.m_pos)  then 
        return 
    end
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 505, true)

    self.ani = cc.Node:create()
    self:addChild(self.ani)
    local dt = 0.1
    local frameTable = {}
    for i=1,13 do
        local frame = CCLoadSprite:call("loadResource", "DragonBattle_"..tostring(i)..".png")
        frameTable[i] = frame
    end
    local spr = CCLoadSprite:call("createSprite", "DragonBattle_0.png")
    self.ani:addChild(spr)
    local frameAnimation = cc.Animation:createWithSpriteFrames(frameTable, dt)
    local frameAnimate = cc.Animate:create(frameAnimation)
    local frameRepeat = cc.RepeatForever:create(frameAnimate)
    spr:runAction(frameRepeat)
    MyPrint("PveAvaterNode:addAttackAni")
end

function PveAvaterNode:addFireNode( dict )
    if dict ~= nil then 
        local tmp = dictToLuaTable(dict)
        dump(tmp,"addFireNode")
        if tonumber(tmp.params.result) == 0 then 
            return 
        end
    end
    if self.par1Node == nil  then 
        self.par1Node = CCNode:create()
    else
        return
    end
    for k = 1,4 do 
        local file = "CityFire_"..tostring(k)
        local par1 = ParticleController:call("createParticle", file)
        self.par1Node:addChild(par1)
        local y = self.avater_sp:getContentSize().height
        par1:setPositionY(-y/4 + 20)
    end
    self:addChild(self.par1Node)
end

function PveAvaterNode:onEnter()
    MyPrint("pveAvaterNode:onEnter",self.base_id)
    local function onRemovePopMenu(ref)
        self:onRemovePopMenu()
    end
    local handler = self:registerHandler(onRemovePopMenu)
    CCSafeNotificationCenter:registerScriptObserver(self,handler,"msg_remove_tilepopup") 

    local function onAddFightAni(ref)
        MyPrint("onAddFightAni")
        self:addAttackAni(ref)
    end
    local handler2 = self:registerHandler(onAddFightAni)
    CCSafeNotificationCenter:registerScriptObserver(self,handler2,"MsgShowOremoveEffect") 
end

function PveAvaterNode:onExit()
    MyPrint("pveAvaterNode:onExit",self.base_id)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_remove_tilepopup")   
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgShowOremoveEffect")    
end

function PveAvaterNode:onRemovePopMenu()
    MyPrint("PveAvaterNode:onRemovePopMenu")
    if self.m_PopMenu ~= nil  then 
        self.m_PopMenu:removeFromParent()
        self.m_PopMenu = nil 
    end
end

function PveAvaterNode:onNodeClick( ... )
    if self.removeTouch or tostring(self.base_id) == "-1" then 
        return 
    end
    if  self.m_PopMenu ~= nil then 
        self.m_PopMenu:removeFromParent()
        self.m_PopMenu = nil 
    end
    local scale = 1
    if  CCCommonUtilsForLua:isIosAndroidPad() then 
        scale = 2.4
    end
    PveController:getInstance():removeTilePopUpMenu()
    MyPrint("self.base_id",self.base_id,"self.m_level",self.m_level)
    self.m_PopMenu =  Drequire("game.Training.PveTilePopUp"):create(self.base_id,self.m_level,self.m_pos)
    if self.m_PopMenu ~= nil then 
        self:addChild(self.m_PopMenu)
        -- self.m_PopMenu:setScale(2.4)
        self.m_PopMenu:setPositionX(-30 * scale)
        self.m_PopMenu:setPositionY(-60 * scale)
        MyPrint("PveTilePopUp:added")
    end
    local xx = self:getPositionX() - 30
    local yy = self:getPositionY() - 60
    -- PveController:getInstance():addTilePopMenu(self.base_id,self.m_level,self.m_pos,xx,yy)
     MyPrint("PveAvaterNode:onTouchEnded over x",xx,"y", yy)
end

function PveAvaterNode:initTouch( ... )
        self.removeTouch = false
	   function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
end


function PveAvaterNode:onTouchBegan(x, y)
    self.removeTouch = false
    if self.avater_sp ~= nil and touchInside(self.avater_sp, x, y) and self.base_id ~= "-1" then 
        MyPrint("-------call PveAvaterNode:avater_sp -----")
        return true
    end
    -- if touchInside(self.touchNode, x, y) then  
    --     MyPrint("-------call PveAvaterNode:onTouchBegan -----")
    --     return true
    -- end
    return false
end

function PveAvaterNode:onTouchMoved(x, y)
    self.removeTouch = true 
end

function PveAvaterNode:onTouchEnded(x, y)
    if self.removeTouch or tostring(self.base_id) == "-1" then 
        return 
    end
    if  self.m_PopMenu ~= nil then 
        self.m_PopMenu:removeFromParent()
        self.m_PopMenu = nil 
    end
    local scale = 1
    if  CCCommonUtilsForLua:isIosAndroidPad() then 
        scale = 2.4
    end
    PveController:getInstance():removeTilePopUpMenu()
    MyPrint("self.base_id",self.base_id,"self.m_level",self.m_level)
    self.m_PopMenu =  Drequire("game.Training.PveTilePopUp"):create(self.base_id,self.m_level,self.m_pos)
    if self.m_PopMenu ~= nil then 
        self:addChild(self.m_PopMenu)
        -- self.m_PopMenu:setScale(2.4)
        self.m_PopMenu:setPositionX(-30 * scale)
        self.m_PopMenu:setPositionY(-60 * scale)
        MyPrint("PveTilePopUp:added")
    end
    local xx = self:getPositionX() - 30
    local yy = self:getPositionY() - 60
    local pos = cc.p(x,y)
    -- PveController:getInstance():addTilePopMenu(self.base_id,self.m_level,self.m_pos,xx,yy)
     MyPrint("PveAvaterNode:onTouchEnded over x",xx,"y", yy)
end

return PveAvaterNode