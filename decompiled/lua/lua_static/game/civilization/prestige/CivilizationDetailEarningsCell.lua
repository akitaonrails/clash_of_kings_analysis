local CivilizationDetailEarningsCell = class("CivilizationDetailEarningsCell", function()
    return cc.Layer:create()
end)

function CivilizationDetailEarningsCell:create(idx)
    local ret = CivilizationDetailEarningsCell.new()
    Drequire("game.civilization.prestige.CivilizationDetailEarningsCell_ui"):create(ret)
    return ret
end

function CivilizationDetailEarningsCell:refreshCell(info , idx)
	local m_info = info

	local name = ""
	if m_info.dialog then
		name = m_info.dialog --该项描述
	end
	self.ui.m_nameLabel:setString(getLang(name))
	local tmp = {}
	local tbl = {}
	self.curValue = 0 
	if m_info.actionLimits then -- "3;33|4;44"
		tbl = string.split(m_info.actionLimits, "|")
		if tbl and #tbl > 0 then
		    for i = 1, #tbl, 1 do
		        tmp = string.split(tbl[i], ";")
		        if #tmp == 2 and m_info.type and m_info.type == tmp[1] then
		        	self.curValue = tonumber(tmp[2]) -- 该项当前值
		        	break
		        end
		    end
		end
	end

    local curPrestige = CivilizationController:getCivilizationPrestige() --当前声望值
    local curLevel = CivilizationController:getReputaTionLevelByPoint(curPrestige) --当前声望等级

	local limitsData = 0
    self.curLimit = 0
	if m_info.limitValue then
		limitsData = m_info.limitValue
		local tmpLimits = string.split(limitsData, "|")
		for i=1, #tmpLimits, 1 do
			local limits = string.split(tmpLimits[i], ";")
			if #limits == 2 and tonumber(limits[1]) == tonumber(curLevel) then
				self.curLimit = limits[2] --该项上限值
				break
			end
		end
	end

-- 2286  分行为-击杀部队行为上限-百分比    石彧    %       =基础值*（1+击杀部队百分比）+击杀部队固定值
-- 2287  分行为-击杀部队行为上限-固定值    石彧          
-- 2288  分行为-击杀野怪行为上限-百分比    石彧    %       =基础值*（1+击杀野怪百分比）+击杀野怪固定值
-- 2289  分行为-击杀野怪行为上限-固定值    石彧          
-- 2290  分行为-攻击联盟boss行为上限-百分比    石彧    %       =基础值*（1+攻击联盟boss百分比）+攻击联盟boss固定值
-- 2291  分行为-攻击联盟boss-固定值    石彧   
	local addPercentage = 0
	local addAbsolute = 0
	if m_info.type == 1 then -- 击杀野怪
		addPercentage = CCCommonUtilsForLua:call("getEffectValueByNum",2288)
		addAbsolute = CCCommonUtilsForLua:call("getEffectValueByNum",2289)
	elseif m_info.type == 3 then --击杀士兵
		addPercentage = CCCommonUtilsForLua:call("getEffectValueByNum",2286)
		addAbsolute = CCCommonUtilsForLua:call("getEffectValueByNum",2287)
	elseif m_info.type == 22 then --联盟BOSS
		addPercentage = CCCommonUtilsForLua:call("getEffectValueByNum",2290)
		addAbsolute = CCCommonUtilsForLua:call("getEffectValueByNum",2291)
	end

	self.curLimit = math.floor(self.curLimit * (1 + addPercentage / 100) + addAbsolute)
	self.minusPercent = 0
	if m_info.condition then
		local tmpCondition = m_info.condition
		local condition = string.split(tmpCondition, ";")
		if #condition == 2 then
			self.minusPercent = tonumber(condition[1]) or 0 -- 衰减点
		end
	end
	self.percent = 0
	if self.curLimit ~= 0 then
		self.percent = (self.curValue / self.curLimit)*100 --当前百分比
		if self.percent > 100 then 
			self.percent = 100
		end
	end
	
	tolua.cast(self.ui.m_rProgress, "cc.ProgressTimer")
	tolua.cast(self.ui.m_yProgress, "cc.ProgressTimer")
	tolua.cast(self.ui.m_gProgress, "cc.ProgressTimer")
	self.ui.m_rProgress:setPercentage(self.percent)
	self.ui.m_yProgress:setPercentage(self.percent)
	self.ui.m_gProgress:setPercentage(self.percent)

	if self.percent >= self.minusPercent and self.percent < 100 then 
		self.ui.m_rProgress:setVisible(false)
		self.ui.m_yProgress:setVisible(true)
		self.ui.m_gProgress:setVisible(false)
		self.ui.m_stateLabel:setString(getLang("175652"))--收益降低
		self.ui.m_stateLabel:setColor(cc.c3b(255,165,0))
	elseif self.percent >= 100 then
		self.ui.m_rProgress:setVisible(true)
		self.ui.m_yProgress:setVisible(false)
		self.ui.m_gProgress:setVisible(false)
		self.ui.m_stateLabel:setString(getLang("175653"))--已达上限
		self.ui.m_stateLabel:setColor(cc.c3b(255,0,0))
	else
		self.ui.m_rProgress:setVisible(false)
		self.ui.m_yProgress:setVisible(false)
		self.ui.m_gProgress:setVisible(true)
		self.ui.m_stateLabel:setString(getLang("175651"))--正常收益
		self.ui.m_stateLabel:setColor(cc.c3b(0,255,0))
	end

	self.ui.m_numLabel:setString(math.ceil(self.percent) .. "%")

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)
end

function CivilizationDetailEarningsCell:onTouchBegan(x, y)
	self.touchType = 0
	if touchInside(self.ui.m_touchNode,x,y) then 
		self.touchType = 1
		self.startPos = cc.p(x , y)
		self.ui.m_numLabel:setString(self.curValue .. "/" .. self.curLimit)
		return true
	end
	return false
end

function CivilizationDetailEarningsCell:onTouchMoved( x, y )
	if self.touchType == 1  and cc.pGetDistance(self.startPos, cc.p(x,y)) > 100 then
		self.ui.m_numLabel:setString(math.ceil(self.percent) .. "%")
	end
end

function CivilizationDetailEarningsCell:onTouchEnded(x, y)
	self.ui.m_numLabel:setString(math.ceil(self.percent) .. "%")
end


function CivilizationDetailEarningsCell:onEnter()
end

function CivilizationDetailEarningsCell:onExit()
end


return CivilizationDetailEarningsCell