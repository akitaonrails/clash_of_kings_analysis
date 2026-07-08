--[[
	龙天赋技能详情视图
	2018.5.25	Awen
]]--


local DragonTalentSkillDetailView = class("DragonTalentSkillDetailView",
    function()
        return PopupBaseView:create()
    end
)
DragonTalentSkillDetailView.__index = DragonTalentSkillDetailView

function DragonTalentSkillDetailView.create(dragonId,talentId)
    local view = DragonTalentSkillDetailView.new()
    Drequire("game.NewDragon.DragonTalentSkillDetailView_ui"):create(view)
    if view:initView(dragonId,talentId) then
        return view
    end
    return ret
end

function DragonTalentSkillDetailView:initView(dragonId,talentId)
    Dprint("DragonTalentSkillDetailView:initView+++",dragonId,talentId)
    self.ui.m_titleLabel:setString(getLang("102271"))       --102271=详情
    self.ui.m_titleLabel1:setString(getLang("5600244"))     --5600244=等级

    local manager = DragonActiveSkillManagerNew.getInstance()
    self.ui.m_titleLabel2:setString(manager:getDescInDetail(dragonId, talentId))
    self.ui.m_titleLabel3:setString(manager:getExtDescInDetail(dragonId, talentId))

    local curLevel = tonumber(manager:getTalentCurLevel(dragonId, talentId)) or 0
    local maxLevel = tonumber(manager:getTalentMaxLevel(dragonId, talentId)) or 1
    

    local data = {}
    for i=1,maxLevel do
        local curParam,curIsper,curParamExt, curIsperExt = manager:getParamWithLevel(dragonId, talentId,i)
        if curIsper=='1' then
            curParam = curParam ..'%'
        end
        local isCurLevel = (curLevel==i)
        table.insert(data, {level=i,param=curParam,isCurLevel=isCurLevel,curParamExt=curParamExt,curIsperExt=curIsperExt})
    end
    self.ui:setTableViewDataSource("m_listTableView", data)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    return true
end

function DragonTalentSkillDetailView:cellSizeForTable(table,index)
    -- Dprint("DragonTalentSkillDetailView:cellSizeForTable+++ "..index)
    return 520,60
end


function DragonTalentSkillDetailView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function DragonTalentSkillDetailView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function DragonTalentSkillDetailView:onTouchMoved(x, y)
    self.touchedInView = false
end

function DragonTalentSkillDetailView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onCloseButtonClick()
    end
end

return DragonTalentSkillDetailView

