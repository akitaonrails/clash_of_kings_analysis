--[[
	desp:新服buff数据相关处理
]]
local NewServerBuffController = class("NewServerBuffController")
local NewServerBuffDataCmd = class("NewServerBuffDataCmd", LuaCommandBase)

local _NewServerBuffController = nil

function NewServerBuffDataCmd.create(createIcon)
	local ret = NewServerBuffDataCmd.new()
	ret:initWithName("newserverbuff.data")
	ret.createIcon = createIcon
	return ret
end

function NewServerBuffDataCmd:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end

	NewServerBuffController.getInstance():setData(tbl, self.createIcon)
end

function NewServerBuffController.getInstance()
	if not _NewServerBuffController then
		_NewServerBuffController = NewServerBuffController.new()
	end
	return _NewServerBuffController
end

function NewServerBuffController:ctor()
	self._isInit = false
	self._dataBackEvent = utils.getEventClass():new()
	-- self.m_configData = {{buff_effectId = 1010, buff_des = 660063, buff_name = 5200188, icon = "artillery_frozen"}, {buff_effectId = 468, buff_des = 660063, buff_name = 5200188, icon = "artillery_frozen"}}
end

function NewServerBuffController:reqData()

	if isCrossServerNow() then
		
		return
	end
	local cmd = NewServerBuffDataCmd.create()
	cmd:send()
end

function NewServerBuffController:reqDataToCreateIcon()

	if isCrossServerNow() then
		
		return
	end
	local cmd = NewServerBuffDataCmd.create(true)
	cmd:send()
end

function NewServerBuffController:setData(data, createIcon)
	self._isInit = true
	self._effectBuffTbl = {}
	if data then 
		if data.startTime then
			self._startTime = data.startTime
		end

		if data.finishTime then
			self._finishTime = data.finishTime
		end

		if data.endTime then 
			self._endTime = data.endTime
		end

		--测试数据
		-- self._finishTime = 1572573600000
		-- self._startTime = 1571917800000
		-- self._endTime = 1572573600000
		-- data.effectObject = {}
		-- data.effectObject["1010"] = 40
		-- data.effectObject["468"] = 50

		if "table" == type(data.effectObject) and not table_is_empty(data.effectObject) then
			local configData, configTable = self:getXMLConfigData()
			
	        for k,v in pairs(data.effectObject) do
	        	local effectBuffTbl = {}
	        	effectBuffTbl.id = k         --作用号id
	        	effectBuffTbl.percent = v 	 --加成百分比
	        	effectBuffTbl.startTime = self._startTime or 0 		--以后可能每个buff单独配时间
	        	effectBuffTbl.endTime = self._endTime or 0

	        	--加入本地配置
				effectBuffTbl.order = 0
				local config = configTable[tonumber(k)]
				if config then
					effectBuffTbl.name = config.buff_name
					effectBuffTbl.desc = config.buff_desc
					effectBuffTbl.order = config.order and tonumber(config.order) or 0
					effectBuffTbl.icon = config.icon
					effectBuffTbl.color = config.color
					effectBuffTbl.type = tonumber(config.buff_type) or 0
				end

	            table.insert(self._effectBuffTbl, effectBuffTbl)
	        end

	        self:sortEffectBuff()
	    end
		self._dataBackEvent:emit()
		if createIcon then
			local _icon_cfg = {iconName = "game.UIComponent.NewServerBuffIcon", iconType = 3, order = 2.04} --迁服buff
			UiCompoentControoller.getIconEvent():emit({icon_cfg = _icon_cfg, eventType = "create"})
		end
		
    end
end

--[[
	buff数据排序
]]
function NewServerBuffController:sortEffectBuff()
    local worldTime = GlobalData:call("getTimeStamp")
    --排序规则：生效buff在前，失效在后
    local sort = function(a, b)
    	local signA = (a.endTime / 1000 > worldTime) and (a.startTime / 1000 < worldTime)
    	local signB = (b.endTime / 1000 > worldTime) and (b.startTime / 1000 < worldTime)
    	if -1 == a.endTime then 
    		signA = true
    	end
    	if -1 == b.endTime then 
    		signB = true
    	end

    	if signB == signA then
    		return a.order > b.order
    	else
    		return signA
    	end
    end
    table.sort(self._effectBuffTbl, sort)
end

function NewServerBuffController:getDataBackEvent()
	return self._dataBackEvent
end

function NewServerBuffController:getBuffData()
	return self._effectBuffTbl
end

function NewServerBuffController:getXMLConfigData()
	if self.m_configData == nil then
		self.m_configData = CCCommonUtilsForLua:getGroupByKey("newserver_buff")
		local tbl = {}
		for k, v in pairs(self.m_configData) do
			tbl[tonumber(v.buff_effectId)] = v
		end
		self.m_configTable = tbl
	end
	return self.m_configData, self.m_configTable
end

function NewServerBuffController:isInit()
	return self._isInit
end

function NewServerBuffController:purge()
	_NewServerBuffController = nil
end

--[[
	最近一个即将消失的buff的剩余时间
]]
function NewServerBuffController:getFirstEndTime()
	local worldTime = GlobalData:call("getTimeStamp")
	local endTime = nil
	if self._isInit then
		if self._effectBuffTbl and not table_is_empty(self._effectBuffTbl) then
			for index, effectBuffTbl in ipairs(self._effectBuffTbl) do
				if -1 ~= effectBuffTbl.endTime then
					if (effectBuffTbl.endTime / 1000 > worldTime) and effectBuffTbl.startTime / 1000 < worldTime then
						if not endTime then
							endTime = effectBuffTbl.endTime / 1000
						elseif effectBuffTbl.endTime / 1000 < endTime then
							endTime = effectBuffTbl.endTime / 1000
						end
					end
				end
			end
		end
	end

	return endTime
end

return NewServerBuffController