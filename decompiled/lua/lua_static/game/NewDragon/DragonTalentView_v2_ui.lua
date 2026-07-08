----------------------------
-- Author: Elex
-- Date: 2018-03-30 Friday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local DragonTalentView_v2_ui = class("DragonTalentView_v2_ui")

--#ui propertys

function DragonTalentView_v2_ui:ctor( uuid, father )
    -- body
    MyPrint("DragonTalentView_v2_ui:ctor")

    self.uuid = uuid
    self.curSkillId = "0"
    self.data = {}
    self.father = father


end

function DragonTalentView_v2_ui.create( uuid, father )
    -- body
    MyPrint("DragonTalentView_v2_ui.create")
    local ret = DragonTalentView_v2_ui.new(uuid, father)
    ret:initSelf()
    return ret
end

function DragonTalentView_v2_ui:initSelf(  )
-- body
-- self:init(true, 0)
--    self:setHDPanelFlag(true)
    MyPrint("DragonTalentView_v2_ui:initSelf")

    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.uuid)

    if nil == dragonInfo then
        return false
    end

    self.dragonId = dragonInfo:call("getBaseId")
    local winsize = cc.Director:getInstance():getIFWinSize()
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "DragonTalentUnlockView"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)

    if nil == node then
        MyPrint("nil == node")
            return false
    end

    local tlayer = cc.Layer:create()

    local function touchHandle( eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end

    self:addChild(tlayer)
    tlayer:setTouchEnabled(true)
    tlayer:setSwallowsTouches(true)
    tlayer:registerScriptTouchHandler(touchHandle)

    self:addChild(node)
    -- self:setContentSize(node:getContentSize())

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

    self:registerScriptHandler(onNodeEvent)

    -- continue


return true
end

function DragonTalentView_v2_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "164820")
end

function DragonTalentView_v2_ui:InitData(uuid, father)
    self.uuid = uuid
    self.curSkillId = "0"
    self.data = {}
    self.father = father
end

function DragonTalentView_v2_ui:onEnter()
    MyPrint("DragonTalentView_v2_ui:onEnter")
end

function DragonTalentView_v2_ui:onExit()
    MyPrint("DragonTalentView_v2_ui:onExit")
end

function DragonTalentView_v2_ui:onTouchBegan( x, y )
    -- body
    MyPrint("DragonTalentView_v2_ui:onTouchBegan")
    return true
end

function DragonTalentView_v2_ui:onTouchEnded( x, y )
    -- body
end


function DragonTalentView_v2_ui:onAddButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddButtonClick", pSender, event)
end

function DragonTalentView_v2_ui:onOneButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOneButtonClick", pSender, event)
end

return DragonTalentView_v2_ui

