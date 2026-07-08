--哨所
local OLegendElfDomePostView = class("OLegendElfDomePostView", cc.Layer)

local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_ElfDomeController = require("game.OutlandLegend.playAble.ElfDome.OLegendElfDomeController").getInstance()

function OLegendElfDomePostView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "OLegend_Elf_face")

    local view = OLegendElfDomePostView.new()
    Drequire("game.OutlandLegend.playAble.ElfDome.OLegendElfDomePostView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function OLegendElfDomePostView:ctor()
end

function OLegendElfDomePostView:initView()
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width, 420))
    self.elfDomeConfig = OL_PlayAbleController:getPlayAbleModle():getOLegendElfDomeConfig()
    return true
end

function OLegendElfDomePostView:getViewContentSize()
    return self:getContentSize()
end

function OLegendElfDomePostView:updateView()
    local keyData = OLegendItemController:getInstance():getItemModle():getItemById(self.elfDomeConfig.doorKey)
    self.ui.m_pSpriteDoorClose:setVisible(not keyData)
    self.ui.m_tipsNode:setVisible(not keyData)
    self.ui.m_pSpriteDoorOpen:setVisible(keyData ~= nil)
    self.ui.m_pControlGo:setVisible(keyData ~= nil)

    if OL_ElfDomeController.phase == OL_ElfDomeController.DomeStage.Default then
        self.ui.m_pLabelTTF7:setString(getLang("52903086"))
    elseif OL_ElfDomeController.phase == OL_ElfDomeController.DomeStage.Default1 then
        self.ui.m_pLabelTTF7:setString(getLang("52903086"))
    end
end

-- Default = 0, --默认阶段
-- LittleMonster = 1,-- 小怪阶段
-- Boss = 2,--boss阶段
-- Default1 = 3,--杀死boss后默认阶段
-- LittleMonster2 = 4,--杀死boss后小怪阶段
-- Boss2 = 5,-- 杀死 boss 后 boss阶段

function OLegendElfDomePostView:onButtonGo()
    local function fun()
        if OL_ElfDomeController.phase == OL_ElfDomeController.DomeStage.Default then
            OL_ElfDomeController:requestChangePhase(OL_ElfDomeController.DomeStage.LittleMonster)
        elseif OL_ElfDomeController.phase == OL_ElfDomeController.DomeStage.Default1 then
            OL_ElfDomeController:requestChangePhase(OL_ElfDomeController.DomeStage.LittleMonster2)
        end
    end
    local dialog = YesNoDialog:call("show", getLang("52903199"), cc.CallFunc:create(fun))
    dialog:call("showCancelButton")
end

function OLegendElfDomePostView:onEnter()
    gNotifierCenter:listen("outlandLegend_fightEnd", self.updateView, self)
    gNotifierCenter:listen("outlandLegend_TaskBlockReward", self.updateView, self)
    self:updateView()
end

function OLegendElfDomePostView:onExit()
    gNotifierCenter:ignore("outlandLegend_fightEnd", self.updateView, self)
    gNotifierCenter:ignore("outlandLegend_TaskBlockReward", self.updateView, self)
end

return OLegendElfDomePostView
