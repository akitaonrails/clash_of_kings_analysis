--[[ 
    激战CoK世界杯查看赛季对话框
    @author: Awen
    @date: 2020-03-02
 ]]
local FestivalActWorldCupSessionView = class("FestivalActWorldCupSessionView", function() return PopupBaseView:create() end)

function FestivalActWorldCupSessionView.create(actId)
    CCLoadSprite:call("loadDynamicResourceByName","festival_answer_question_race_face")

    local view = FestivalActWorldCupSessionView.new()
    Drequire("game.FestivalActivities.FestivalActWorldCupSessionView_ui"):create(view)
    view:initView(actId)
    return view
end

function FestivalActWorldCupSessionView:initView(actId)
    registerTouchHandler(self)

    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",actId,"para1")
    if para1 then
        local data = {}
        for i,v in ipairs(string.split(para1, "|") or {}) do
            table.insert(data, string.split(v, ";"))
        end
        self.ui:setTableViewDataSource("m_tableView", data)
    end
end

function FestivalActWorldCupSessionView:onClickBtnClose()
	self:call("closeSelf")
end

-------------------------------------------------------------- 
function FestivalActWorldCupSessionView:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    return true
end

function FestivalActWorldCupSessionView:onTouchMoved(x, y)
end

function FestivalActWorldCupSessionView:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_bg, x, y) and not isTouchInsideVis(self.ui.m_bg, self.touchX, self.touchY) then
        self:onClickBtnClose()
    end
end

return FestivalActWorldCupSessionView