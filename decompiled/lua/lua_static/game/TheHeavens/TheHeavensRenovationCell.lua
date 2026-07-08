-- 天空之境-改造装置cell
local TheHeavensRenovationCell = class("TheHeavensRenovationCell", 
    function()
        return cc.Layer:create()
    end
)

function TheHeavensRenovationCell:create(data, idx)
    local view = TheHeavensRenovationCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"TheHeavensRenovationCell.ccbi",0,nil,true, {"onClickUp"})
    if view:initView(data, idx) then
        return view
    end
    return nil
end

function TheHeavensRenovationCell:initView(data, idx)
    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
    self.info = data
    self.m_idx = idx
    
    self:refreshNode(data, idx)
    if data and data.id == "56017804" then
        LuaScriptGuideController:getInstance():addUI("SkyExplore_Skill_1", self.ui.m_upBtn)
    end
    return true
end

function TheHeavensRenovationCell:refreshNode(data, idx)
    local lockState = self.thCtrl:checkUpCondition(data.id, 0)-- 未解锁0级
    local picName = data.icon..".png" 
    if not lockState then
        picName = data.icon.."W.png" 
    end
    local sf = CCLoadSprite:call("getSF", picName)
    if sf then
        self.ui.m_icon:setSpriteFrame(sf)
    end
end

function TheHeavensRenovationCell:onClickUp(pSender, event) 
    local view = Drequire("game.TheHeavens.TheHeavensRenovationDetailView"):create(self.info)
    PopupViewController:addPopupView(view)
end

return TheHeavensRenovationCell
