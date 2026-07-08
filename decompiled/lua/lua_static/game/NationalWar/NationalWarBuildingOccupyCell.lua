local NationalWarBuildingOccupyCell = class("NationalWarBuildingOccupyCell",
    function()
        return cc.Layer:create()
    end
)
local nwCtl = require("game.NationalWar.NationalWarController").getInstance()

NationalWarBuildingOccupyCell.__index = NationalWarBuildingOccupyCell

function NationalWarBuildingOccupyCell:create(idx)
    local ret = NationalWarBuildingOccupyCell.new()
    require("game.NationalWar.NationalWarBuildingOccupyCell_ui"):create(ret)
    return ret
end

function NationalWarBuildingOccupyCell:refreshCell(info, idx)
    local pointX = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(info.bId), "x")
	local pointY = CCCommonUtilsForLua:call("getPropByIdGroup", "ek_building", tostring(info.bId), "y")
    self.m_pos = ccp(tonumber(pointX), tonumber(pointY))
    local pic = ""
    self.info = info
    if self.info.ekServer and self.info.ekServer ~= "0" then
		self.ui.m_lbl1:setString("#" .. self.info.ekServer)
	else
		self.ui.m_lbl1:setString(getLang("108714"))
    end
    
    self.timeConfig = self.info.timeConfig 
    self.m_endTime = math.min(tonumber(self.info.oet), tonumber(self.info.et))
    self.m_startTime = math.max(tonumber(self.info.ost), tonumber(self.info.st))
    local now = WorldController:call("getInstance"):call("getTime")
    if self.info.os then
        if self.info.os == "0" then -- 没有占领者
            self.ui.m_lbl2:setPositionY(50)
            if now <  self.m_startTime then -- 保护中
                self.ui.m_lbl2:setString(getLang("165081"))
                self.ui.m_lbl3:setString(getLang("108714"))
            elseif now < self.m_endTime then --防守中
                pic = "ek_defense_icon.png"
                self.ui.m_lbl2:setString(getLang("9200918", ("#" .. self.info.ekServer)))
                self.ui.m_lbl3:setString(getLang("108714")) -- 最终归属无
            else -- 防守成功
                self.ui.m_lbl2:setString(getLang("5200281", ("#" .. self.info.ekServer)))
                self.ui.m_lbl3:setString("#" .. self.info.ekServer)
            end
        else
            if now > self.m_endTime then
                self.ui.m_lbl2:setPositionY(50)
                local occupyTime = self.m_endTime - self.m_startTime
                if occupyTime >= self.timeConfig * 60000 then 
                    if self.info.os == self.info.ekServer then
                        self.ui.m_lbl2:setString(getLang("5200281", ("#" .. self.info.ekServer))) --防守成功
                    else
                        self.ui.m_lbl2:setString(getLang("5200280", ("#" .. self.info.os))) -- 占领成功
                    end
                    self.ui.m_lbl3:setString("#" .. self.info.os)
                else --防守成功
                    self.ui.m_lbl2:setString(getLang("5200281", ("#" .. self.info.ekServer)))
                    self.ui.m_lbl3:setString("#" .. self.info.ekServer)
                end
            elseif now <= self.m_endTime and now > self.m_startTime then
                pic = "ek_occupied_icon.png"
                self.ui.m_lbl2:setPositionY(70)
                self.ui.m_lbl2:setString(getLang("9200939", ("#" .. self.info.os)))
                self.ui.m_progressNode:setVisible(true)
                self:update(1)
            end
        end
    end

    self.ui.m_lblBtn:setString(getLang("9700322"))

    local sf = CCLoadSprite:call("getSF", pic)
    if sf then
        self.ui.m_sprIcon:setSpriteFrame(sf)
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprIcon, 40, true)
    end
end

function NationalWarBuildingOccupyCell:onClickConfirm()
    nwCtl:gotoNaitonalWarServerMap(self.m_pos)
end

function NationalWarBuildingOccupyCell:onEnterFrame()
end

function NationalWarBuildingOccupyCell:onEnter()
    self.m_entryId =
		self:getScheduler():scheduleScriptFunc(
		function(dt)
			self:update(dt)
		end,
		1,
		false
	)
end

function NationalWarBuildingOccupyCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function NationalWarBuildingOccupyCell:update(dt)
	if self.m_endTime and self.m_startTime and self.m_startTime < self.m_endTime then
		local now = WorldController:call("getInstance"):call("getTime")
        local occupyTime = now - self.m_startTime
        local totalTime = self.timeConfig * 60000
		occupyTime = math.min(occupyTime, totalTime)
		if occupyTime > 0 then
			occupyTime = math.min(occupyTime, totalTime)
			self.ui.m_lbl4:setString(CC_SECTOA(occupyTime / 1000))
			self.ui.m_progress:setScaleX(math.min(occupyTime / totalTime, 1))
		else
			self.ui.m_lbl4:setString("00:00:00")
			self.ui.m_progress:setScaleX(0)
		end
	end
end

return NationalWarBuildingOccupyCell
