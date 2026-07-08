-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-01-15 20:43:14
local MultiplyGiftFinal = class("MultiplyGiftFinal", PopupBaseView, utils.getAutoManageClass())

local MyCDLabelSuper = require("utils.cdLabel")
local MyCDLabel = class("MyCDLabel",MyCDLabelSuper)
MultiplyGiftFinal.MyCDLabel = MyCDLabel

function MyCDLabel.create(ui_ins,innerText,timeDuration,schedule_cb,timeStep,postfix,prefix,otherParams)
    assert(innerText)
    local ret = MyCDLabel.new()
    ret.m_uiIns = ui_ins
    ret.isValidInnerText = MyCDLabel.isValidInnerText
    ret.updateTime = MyCDLabel.updateTime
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
    local is_min = hour == 0
	return is_min and string.format("%02d%02d0", min, sec) or string.format("%01d%02d%02d",hour, min, sec),is_min
end

function MyCDLabel:updateTime( )
    self.m_nowCount = self.m_nowCount + self.m_timeStep

    local leftTime = math.max(self.m_timeDuration - self.m_nowCount,0)
    local nowCount = self.m_timeDuration - leftTime
    local fst,is_min = self:format_time(leftTime)
    self.m_uiIns:switchTimeLayout(is_min)
    self.m_innerText:setString(fst)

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


function MultiplyGiftFinal:ctor()
end

function MultiplyGiftFinal:create(data)
    local view = MultiplyGiftFinal.new()
    Drequire("game.activity.MultiplyGift.MultiplyGiftFinal_ui"):create(view, 0)
    if view:initView(data) then return view end
end

function MultiplyGiftFinal:onEnter()

end

function MultiplyGiftFinal:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function MultiplyGiftFinal:onExit()
  
end

function MultiplyGiftFinal:onCleanup()
end

function MultiplyGiftFinal:initView(data)
	self.m_mgrIns = require("game.activity.MultiplyGift.MultiplyGiftMgr").getInstance()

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

	local minute_layout = {
		{self.ui.m_numkuang1,-139},
		{self.ui.m_numkuang3,99},
		{self.ui.m_spl1,-72},
		{self.ui.m_spl2,169},
	}

	local hour_layout = {
		{self.ui.m_numkuang1,-109},
		{self.ui.m_numkuang3,131},
		{self.ui.m_spl1,-177},
		{self.ui.m_spl2,62},
	}

	self.m_allLayout = {minute_layout,hour_layout}

	local spr_arr = {}
	for i=1,5 do
		table.insert(spr_arr,self.ui[string.format("m_num%d",i)])
	end
	local sprLabel = Drequire("utils.spriteLabel").create("",num_png_map,spr_arr)
	sprLabel:setString("1234")
	self:addChild(sprLabel)

	local sprLabel2 = Drequire("utils.spriteLabel").create("",num_png_map,{self.ui.m_lastNum})
	self:addChild(sprLabel2)
	sprLabel2:runAction(cc.RepeatForever:create(cc.ActionFloat:create(1,99,0,function ( tv )
		sprLabel2:setString(tostring(math.floor(tv/10)))
	end)))

	local lt = (tonumber(data.timeLimitEnd) or 0) / 1000
	self.m_cdComp = MyCDLabel.create(self,sprLabel,lt,{{func=function (  )
		self:closeSelf()
	end}})
	self:autoManageNode(self.m_cdComp)

	local staticTextArr = {
		{self.ui.m_dailyDesc,"9900150"},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2],v[3]))
	end

	local en = data.exchangeBuyNum or {}
	for k,v in pairs(en) do
		cclog("tellLibaoIsNormal %s",k)
		if not self.m_mgrIns:tellLibaoIsNormal(k) then
			local pLibao = LiBaoController.getInstance():getGoldExchangeItemById(k)
			local label = pLibao and LuaController:call("getDollarString", pLibao.dollar, pLibao.product_id) or getLang("103073")
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn, label)
			self.m_eId = k
			break
		end
	end

	self:registerTouchFuncs()
    return true
end

function MultiplyGiftFinal:onTouchBegan( x,y )
	if x < 1 and y < 1 then
		return false
	end
	if not isTouchInside(self.ui.m_bg,x,y) then
		return true
	end
	return false
end

function MultiplyGiftFinal:onTouchMoved(x, y)

end

function MultiplyGiftFinal:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_bg,x,y) then
		self:closeSelf()
	end
end

function MultiplyGiftFinal:onBuyBtnClick(pSender, event)
	if utils.delayClickBtn( pSender, 10 ) then
		return
	end

	local eid = self.m_eId
	if not eid then
		return
	end
    LiBaoController.getInstance():callPayment(eid)
end


function MultiplyGiftFinal:switchTimeLayout( isMinite )
	local idx = isMinite and 1 or 2
	local tl = self.m_allLayout[idx]

	if isMinite then
		if not self.m_hadSetMinuteLayout then
			self.m_hadSetMinuteLayout = true
			self:_switchTimeLayout(isMinite,tl)
		end
	else
		if not self.m_hadSetHourLayout then
			self.m_hadSetHourLayout = true
			self:_switchTimeLayout(isMinite,tl)
		end
	end
end

function MultiplyGiftFinal:_switchTimeLayout( isMinite,tl )
	self.ui.m_num5:setVisible(not isMinite)
	self.ui.m_lastNum:setVisible(isMinite)

	for _,v in ipairs(tl) do
		v[1]:setPositionX(v[2])
	end
end

return MultiplyGiftFinal