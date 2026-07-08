local FlyHintManager = class("FlyHintManager")

local flyHintManager = flyHintManager or nil

function FlyHintManager.getManager()
    if flyHintManager == nil then
        flyHintManager = FlyHintManager.new()
    end

    return flyHintManager
end

function FlyHintManager:ctor()
    self.tips = {}
    self.showFlyHint = false

    registerScriptObserver(self, self.next, "FlyHintManager:next")
end

function FlyHintManager:next()
    self.showFlyHint = false
    self:deQueue()
end

function FlyHintManager:enQueue(tip)
    local t = dictToLuaTable(tip)
    if t then  self.tips[#self.tips + 1] = t end
    if self.showFlyHint == false then self:deQueue() end
end

function FlyHintManager:deQueue()
    if #self.tips > 0 and self.showFlyHint == false then
        local tip = table.remove(self.tips, 1)
        self:showHint(tip)
    end
end

function FlyHintManager:showHint(data)
    local tipLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_TIP)
    if tipLayer and data then
        local hint = Drequire("game.flyHint.LuaFlyHint"):create(data)
        if hint then
            hint:setTag(666)
            tipLayer:addChild(hint)
            self.showFlyHint = true
        else
            self.showFlyHint = false
        end
    end
end

function FlyHintManager:onSceneChanged()
    -- local tipLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_TIP)
    -- if tipLayer then
    --     tipLayer:removeChildByTag(666)
    -- end
    -- self:next()
end

function FlyHintManager:addKingLoginTip()
    local Isetting_KingNotification = cc.UserDefault:getInstance():getBoolForKey("Isetting_KingNotification", true)
    if Isetting_KingNotification then
        local kingName = GlobalData:call("getPlayerInfo"):getProperty("name")
        local tbl = {}
        tbl.params = {}
        tbl.params.special = "32285001"
        tbl.tip = getLang("112180", kingName)
        self:enQueue(luaToDict(tbl))
    end
end

function FlyHintManager:purge()
    unregisterScriptObserver(self, "FlyHintManager:next")
    flyHintManager = nil
    local tipLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_TIP)
    if tipLayer then
        tipLayer:removeChildByTag(666)
    end
end

return FlyHintManager