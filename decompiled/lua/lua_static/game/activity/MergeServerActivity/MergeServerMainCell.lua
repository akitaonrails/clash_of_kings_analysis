local MergeServerMainCell =
    class(
    "MergeServerMainCell",
    function()
        return cc.Layer:create()
    end
)

function MergeServerMainCell:create(idx)
    local view = MergeServerMainCell.new()
    Drequire("game.activity.MergeServerActivity.MergeServerMainCell_ui"):create(view, 0)
    return view
end

function MergeServerMainCell:refreshCell(info, idx)
    self.day = info.day
    self.ui.m_activityTitle:setString(getLang("561073", self.day))
    local beSelected = info.selectCb(self)
	self.ui.m_selectSp:setVisible(beSelected)
end

function MergeServerMainCell:getDay()
	return self.day
end

function MergeServerMainCell:select()
	self.ui.m_selectSp:setVisible(true)
end

function MergeServerMainCell:unSelect()
	self.ui.m_selectSp:setVisible(false)
end

return MergeServerMainCell
