-- @Author: tangwen
-- @Date:   2019-06-06 14:03:14
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-14 13:08:29
local BasinRateViewCell = class("BasinRateViewCell", cc.TableViewCell)

function BasinRateViewCell:ctor()
end
   

function BasinRateViewCell:create()
    local view = BasinRateViewCell.new()
    Drequire("game.activity.GoldBasin.BasinRateViewCell_ui"):create(view, 0)
    if view:initView() then return view end
end

function BasinRateViewCell:onEnter()

end

function BasinRateViewCell:onExit()
  
end

function BasinRateViewCell:initView()

    return true
end

function BasinRateViewCell:refreshCell( info,idx )
	self.ui.m_labDes:setString(info[1])
	self.ui.m_labCount:setString(info[2])
end


return BasinRateViewCell