-- 周年庆阶段活动-积分获取页
local StageTaskNAMethodView = class("StageTaskNAMethodView", function ( )
    return PopupBaseView:create()
end)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function StageTaskNAMethodView:create(data, viewSize) 
    local view = StageTaskNAMethodView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"StageTaskNAMethodView.ccbi",0,nil,true,{'onClickClose'})
    if view:initView(data) == false then
        return nil
    end
    return view
end

function StageTaskNAMethodView:initView(data)
    if not data then return end

    self.ctrl = require("game.anniversary11.StageTaskNA.StageTaskNAController").getInstance()
    self.data = data
    registerTouchHandler(self)
    self.ui.m_titleLabel:setString(getLang("53119820"))
    self:initTableView()

    local cellListData = self:getShowList()
    self.cellListData = cellListData
    self:setTableViewDataSource("m_contentTable", cellListData)
    return true
end

function StageTaskNAMethodView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.anniversary11.StageTaskNA.StageTaskNAMethodCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		10, "StageTaskNAMethodCell")
end

function StageTaskNAMethodView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function StageTaskNAMethodView:cellSizeForTable(tab, idx)
    local cellData = self.cellListData[idx+1]
    local height = cellData.type == "1" and 60 or 86
    return 560,height
end 

function StageTaskNAMethodView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function StageTaskNAMethodView:onTouchMoved(x, y)
end

function StageTaskNAMethodView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:onClickClose()
    end
end

function StageTaskNAMethodView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end

function StageTaskNAMethodView:getShowList()
    self.m_info = self.ctrl:getInfo()
    self.m_currentStage = self.ctrl.m_currentStage
    
    local stageNum = tonumber(self.data.stage)
    local list = self.ctrl:getTasksByStage(stageNum)
    local cellListData = {}
    for i,v in ipairs(list) do
        v.type = "2"
        v.canGo = self.m_currentStage == stageNum
        v.data = self.data
        table.insert(cellListData,v)
    end
    if self.m_currentStage ~= stageNum then
        local str = self.m_currentStage > stageNum and "690325" or "53119821"
        local txtcolor = self.m_currentStage > stageNum and cc.c3b(199, 54, 41) or cc.c3b(238, 240, 179)
        local oneData = { desc = str,type = "1", data = self.data, color = txtcolor}
        table.insert(cellListData, 1, oneData)
    end

    return cellListData
end


function StageTaskNAMethodView:onEnter()
    registerScriptObserver(self, self.onClickClose, 'msg_close_stageTaskNAMethod')
end

function StageTaskNAMethodView:onExit()
    unregisterScriptObserver(self, "msg_close_stageTaskNAMethod")
end

return StageTaskNAMethodView