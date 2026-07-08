-- battlepas获奖信息列表view

local BattlePassNoticeView = class("BattlePassNoticeView", Drequire("game.activity.LuckyRoulette.LuckyRouletteAllNoticeView"))
local TableViewSmoker = Drequire("Editor.TableViewSmoker")


function BattlePassNoticeView:create(data)
	local view = BattlePassNoticeView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"LuckyRouletteAllNoticeView.ccbi",0,viewSize,true,
        {"onOkBtnClick"})
    if view:initView(data) then
        return view
    end
end

function BattlePassNoticeView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.battlepass6.BattlePassNoticeCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		5, "BattlePassNoticeCell")
end


return BattlePassNoticeView