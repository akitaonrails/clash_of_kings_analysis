-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-23 13:46:14
local BlackFriday2019HotLabel = class("BlackFriday2019HotLabel", cc.Node)

local MyCDLabelSuper = require("utils.cdLabel")
local MyCDLabel = class("MyCDLabel",MyCDLabelSuper)

function MyCDLabel.create(ui_ins,innerText,timeDuration,schedule_cb,timeStep,postfix,prefix,otherParams)
    assert(innerText)
    local ret = MyCDLabel.new()
    ret.m_uiIns = ui_ins
    -- ret.isValidInnerText = MyCDLabel.isValidInnerText
    -- ret.updateTime = MyCDLabel.updateTime
    ret:initWithParam(innerText,timeDuration,schedule_cb,timeStep,postfix,prefix,otherParams)
    return ret
end

function MyCDLabel:isValidInnerText(  )
    local invalid = not self.m_innerText or not tolua.type(self.m_innerText, "cc.Node")
    return not invalid
end

local SEC_OF_MIN  = 60
local SEC_OF_HOUR = 3600
local SEC_OF_DAY = 86400

function MyCDLabel:format_time(t)
    local hour = math.floor(t / SEC_OF_HOUR)
    local min  = math.floor ((t % SEC_OF_HOUR) / SEC_OF_MIN)
    local sec  = t - hour * SEC_OF_HOUR - min * SEC_OF_MIN
    return string.format("%02d%02d%02d",hour, min, sec)
end

function MyCDLabel:updateTime( )
    self.m_nowCount = self.m_nowCount + self.m_timeStep

    local leftTime = math.max(self.m_timeDuration - self.m_nowCount,0)
    local nowCount = self.m_timeDuration - leftTime
    self.m_innerText:setString(self:format_time(leftTime))

    if leftTime <= 0 then
        self:onTimeEnd()
    end
    
    if self.m_schedule_cb then
        for i,v in ipairs(self.m_schedule_cb) do
            if not v.__hadCalled and v.func and ((v.timePassed or self.m_timeDuration) <= nowCount) then
                v.__hadCalled = true
                if i == #self.m_schedule_cb and self.m_timeDuration <= nowCount then
                    self:cleanHadCalled()
                end
                v.func()
            end
        end
    end
end

function BlackFriday2019HotLabel:ctor( callback )
	self.m_callback = callback

	utils.loadCCB(self,"ccbi/BlackFriday2019HotLabel.ccbi")

	local num_png_map = {
			["0"] = "mul_gi_000.png",
			["1"] = "mul_gi_001.png",
			["2"] = "mul_gi_002.png",
			["3"] = "mul_gi_003.png",
			["4"] = "mul_gi_004.png",
			["5"] = "mul_gi_005.png",
			["6"] = "mul_gi_006.png",
			["7"] = "mul_gi_007.png",
			["8"] = "mul_gi_008.png",
			["9"] = "mul_gi_009.png",
		}

	local tn = Drequire("utils.numLabel"):create(num_png_map,"MulGift_face")
	tn:setScale(0.4)
	self.m_sprLabelRoot = tn
	self.m_numRoot:addChild(tn)

	local staticTextArr = {
		{self.m_txt2,"9800102"},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2],v[3]))
	end

	local buttonTextArr = {
		{self.m_buyBtn,"9800104"},
	}

	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end

	self.m_buyBtn:addHandleOfControlEvent(function (  )
		utils.showHelp( getLang("9800105"), getLang("9800104") )
	end,cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
end

function BlackFriday2019HotLabel:getCdComp(  )
	return self.m_cdComp
end

function BlackFriday2019HotLabel:setNextStamp( timeStamp )
	local cdComp = self.m_cdComp
	if not cdComp then
		local tn = self.m_sprLabelRoot
		local sprLabel = tn.m_sprLabel1

		cdComp = MyCDLabel.create(tn,sprLabel,timeStamp,{{func=function (  )
			if self.m_callback then
				self.m_callback()
			end
		end}})

		self.m_cdComp = cdComp
	else
		cdComp:reset(timeStamp)
	end
end

function BlackFriday2019HotLabel:setRoundNum( roundNum )
	self.m_txt1:setString(getLang("9800101",roundNum))
end

function BlackFriday2019HotLabel:setState( state )
	self.m_txt2:setString(getLang(state == '1' and "9800102" or "9800103"))
end

return BlackFriday2019HotLabel