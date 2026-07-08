-- @Author: haoyanwei
-- @Date:   2020-02-19 17:26:02
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-02-19 18:20:13
-- 战报里阵法详情
--[[
combatReportV2里和aormationDetail平级
formationDetail(obj)
  balls(array) 里面是obj
    basicId(String)
    lv(int)
]]
local FTPositionItem = Drequire('game.formationTrain.main.FTPositionItem')
local FTBattleReportDetail = class('FTBattleReportDetail', function() return PopupBaseView:create() end)
function FTBattleReportDetail.create(data)
    local view = FTBattleReportDetail.new()
    Drequire("game.formationTrain.common.FTBattleReportDetail_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
end
 
function FTBattleReportDetail:initView(data)
	registerTouchHandler(self)
	local control = FormationTrainCtr:getInstance()
	local bagModel = control:getBagModel()
	self.pageData = bagModel:parseBattleReport(data.balls)

	self:initPositionItems()
	return true
end

function FTBattleReportDetail:initPositionItems( ... )
	--8个位置
	for i=1,8 do
		local item = FTPositionItem:create(i)
		self.ui['m_node'..i]:addChild(item)
		local itemData = self.pageData[i]
		item:refreshItem(itemData)
		item:setBtnEnabled(false)
	end
end

-- 点击关闭
function FTBattleReportDetail:onClickBtnClose()
    PopupViewController:call("removePopupView", self)
end

function FTBattleReportDetail:onTouchBegan(x, y)
    if touchInside(self.ui.m_bg, x, y) then
        return false
    end
    return true
end

function FTBattleReportDetail:onTouchMoved(x, y)
end

function FTBattleReportDetail:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return FTBattleReportDetail