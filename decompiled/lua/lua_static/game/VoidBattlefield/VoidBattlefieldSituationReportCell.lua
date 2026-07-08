local VoidBattlefieldSituationReportCell = class("VoidBattlefieldSituationReportCell", function()
    return cc.Layer:create()
end)

VoidBattlefieldSituationReportCell.__index = VoidBattlefieldSituationReportCell
function VoidBattlefieldSituationReportCell:create(idx)
    local ret = VoidBattlefieldSituationReportCell.new()
	require("game.VoidBattlefield.VoidBattlefieldSituationReportCell_ui"):create(ret)
	
	local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret:setTouchEnabled(true)
    ret:registerScriptTouchHandler(onTouch)
	ret:setSwallowsTouches(false)
	
    return ret
end

function VoidBattlefieldSituationReportCell:refreshCell(info , idx)
	self.m_info = info
	local insert_time = tonumber(self.m_info.insert_time) 
	self.ui.m_descTxt:setString(self:setStr())
    -- 防爆框
    local cellWidth =self:getContentSize().width;
    cellWidth = cellWidth * 2 / 3 - 10;
    local fw = self.ui.m_descTxt:getContentSize().width
    if fw>0 and fw>cellWidth then
        self.ui.m_descTxt:setScaleX(cellWidth/fw)
    end

	local worldTime = GlobalData:call("shared"):call("getWorldTime")
	local changeTime = GlobalData:call("shared"):call("changeTime", insert_time / 1000)
	local dt = worldTime - changeTime
	local timestr = ""
	local timedt = 0
	if (dt >= 24 * 60 * 60) then
		timedt = math.floor(dt / (24 * 60 * 60))
		timestr = tostring(timedt)
		timestr = timestr .. getLang("105592")
	elseif (dt >= 60 * 60) then
		timedt = math.floor(dt / (60 * 60))
		timestr = tostring(timedt)
		timestr = timestr .. getLang("105591")
	elseif (dt >= 60) then
		timedt = math.floor(dt / 60)
		timestr = tostring(timedt)
		timestr = timestr .. getLang("105590")
	else
		timestr = "1"
		timestr = timestr .. getLang("105590")
	end

	timestr = timestr .. " "
	timestr = timestr .. getLang("105593")
	self.ui.m_timeTxt:setString(timestr)
end

function VoidBattlefieldSituationReportCell:setStr()
	local str = ""
	local ownSid = tonumber(self.m_info.sid) 
	local mainType = tonumber(self.m_info.type) 
    local content = self.m_info.content
    local subType = tonumber(content.type) 
	
	if mainType == 1 then      -- 报名攻击
		if subType == 1 then  -- 攻击方
		    str = _lang_1('4514046', "#"..content.def_sid)
		elseif subType == 2 then --防守方
			str = _lang_1('4514047', "#"..content.def_sid)
		else                   -- 起义方
			if tonumber(content.start_sid) == ownSid then -- 自己起义
				-- str = _lang_1('4514046', "#"..content.def_sid)
				str = _lang("4514140")
			else 
				str = _lang_1('4514047', "#"..content.def_sid)
			end
		end 
	elseif mainType == 2 then  -- 开始战斗
		str = _lang_1('4514050', "#"..content.def_sid)
	elseif mainType == 3 then  -- 战斗结束
		if tonumber(content.result) == 1 then -- 战斗胜利
			str = _lang_1('4514093', "#"..content.target_sid)
		else -- 战斗失败
			str = _lang_1('4514049', "#"..content.target_sid)
		end
	elseif mainType == 4 then  -- 高官职发言
		str = content.nickname .. ":" .. content.content
	elseif mainType == 5 then  -- 战斗当前形势
	else 
	end

	return str
end

function VoidBattlefieldSituationReportCell:onEnterFrame()

end

function VoidBattlefieldSituationReportCell:onEnter()
   
end

function VoidBattlefieldSituationReportCell:onExit()
   
end

function VoidBattlefieldSituationReportCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_pScale9Sprite1, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end
    return false
end

function VoidBattlefieldSituationReportCell:onTouchMoved(x, y)
end

function VoidBattlefieldSituationReportCell:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInside(self.ui.m_pScale9Sprite1, x, y) then
		
    end
end

return VoidBattlefieldSituationReportCell