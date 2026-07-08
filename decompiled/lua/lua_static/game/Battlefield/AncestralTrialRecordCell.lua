--[[
	先祖战场：战绩单元格
	2018.8.15	Awen	
]]

local AncestralTrialRecordCell = class("AncestralTrialRecordCell", 
	function ( )
		return cc.TableViewCell:create()
	end
)
AncestralTrialRecordCell.__index = AncestralTrialRecordCell

function AncestralTrialRecordCell.create(  )
    local view = AncestralTrialRecordCell.new()
    Drequire("game.Battlefield.AncestralTrialRecordCell_ui"):create(view, 0)
    return view
end

function AncestralTrialRecordCell:refreshCell( info, idx )
    -- dump(info, 'AncestralTrialRecordCell:refreshCell')
    -- 名次
    self.ui.m_labelRank:setString(getLang('165225',info.rank))         --165225=第{0}名

    -- 积分
    local _score = tonumber(info.score) or 0
    self.ui.m_labelScore:setString(CC_CMDITOA(_score))

    -- 击杀数
    local _kill = tonumber(info.killnum) or 0
    self.ui.m_labelKill:setString(_kill)

    -- 时间
    local _time = tonumber(info.endTime) or 0
    _time = _time / 1000
    local _now = GlobalData:call("getTimeStamp")
    if _now > _time then
        local _offset = _now - _time
        if _offset < 86400 then
            local _hour = math.floor(_offset / 3600)
            self.ui.m_labelTime:setString(getLang('3200099', _hour))  --3200099={0}小时前
        else
            local _day = math.floor(_offset / 86400)
            self.ui.m_labelTime:setString(getLang('3200097', _day))  --3200097={0}天前
        end
    end
end


return AncestralTrialRecordCell