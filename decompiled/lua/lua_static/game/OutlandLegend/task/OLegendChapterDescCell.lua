local OLegendChapterDescCell = class("OLegendChapterDescCell",
    function()
        return cc.Layer:create()
    end
)
OLegendChapterDescCell.__index = OLegendChapterDescCell
local OL_ChapterController = require("game.OutlandLegend.task.OLegendChapterController").getInstance()

function OLegendChapterDescCell:create(data)
    local ret = OLegendChapterDescCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"OLegendChapterDescCell.ccbi",0,nil,true,{"onCollectClicked","onClickTaskGroup"})
	if ret:initView(data) then
		return ret
    end
    return nil
end

function OLegendChapterDescCell:initView(data)
    self:addDescPar()

    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    local guideid = OL_ChapterController:getRecommendGroupId()
    if data.id == guideid then 
		LuaScriptGuideController:getInstance():addUI("OldKing_Task_Chushizhidi_Goto_Btn", self.ui.m_btnTaskGroup)
	end
    return true
end

function OLegendChapterDescCell:refreshCell(data, idx)
    self.data = data
    self.idx = idx

    self.ui.m_taskgroupTxt:setString(getLang(self.data.name))
    local unlockState = self.data.unlockState
    self.ui.m_lockSpr:setVisible(not unlockState)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_collectBtnSpr, true)
    self.ui.m_collectBtnSpr:setVisible(unlockState and self.data.collect ~= "1")
    self.ui.m_collectedBtnSpr:setVisible(unlockState and self.data.collect == "1")
    self.ui.m_particleNode:setVisible(self.data.showPar)

    local redCount = OL_ChapterController:getTaskGroupRedPt(self.data.id)
    self.ui.m_redPt:setVisible(redCount>0)
end

function OLegendChapterDescCell:addDescPar()
	for i = 0, 2 do
        if i ~= 1 then 
            local particle = ParticleController:call("createParticle", "PackageSuperValue_"..i, {0, 0})
            particle:setScale(0.8)
            self.ui.m_particleNode:addChild(particle)
            particle:setContentSize(cc.size(9999, 9999))
        end
    end
end

function OLegendChapterDescCell:onCollectClicked()
	if table.isNilOrEmpty(self.data) then return end
	local collect = self.data.collect == "1" and 0 or 1
	OL_ChapterController:reqChangeTaskGroupCollectState(self.data.id, collect)
end

function OLegendChapterDescCell:onClickTaskGroup()
	gNotifierCenter:trigger("outlandLegend_TaskGroupCellClick", self.data)
end

return OLegendChapterDescCell
