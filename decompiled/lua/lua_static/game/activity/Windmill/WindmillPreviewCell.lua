-- @Author: tangwen
-- @Desc:   丰收礼金预览cell
-- @Note:   None
local WindmillPreviewCell = class("WindmillPreviewCell", cc.TableViewCell)

function WindmillPreviewCell:ctor()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"WindmillPreviewCell.ccbi",0,viewSize,true)
    self:initView()
end

function WindmillPreviewCell:initView()
    return true
end

function WindmillPreviewCell:refreshCell( info,idx )
	local t_time = info.time and os.date("%Y-%m-%d %H:%M:%S",tonumber(info.time) / 1000) or ''
	self.ui.m_timeLabel:setString(t_time)
	self.ui.m_infoLabel:setString(self:getMgrIns():parseSpeaker(info))
end

function WindmillPreviewCell:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.activity.Windmill.WindmillMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

return WindmillPreviewCell