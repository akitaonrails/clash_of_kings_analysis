
-- 方尖碑Buff管理
FangJianBeiEffectMgr = class("FangJianBeiEffectMgr")

local __instance = nil


function FangJianBeiEffectMgr:ctor()

	self.m_effect = {}
	self.m_isInit = false
	self.m_needUpdate = true
end


function FangJianBeiEffectMgr.getInstance()
    if nil == __instance then
        __instance = FangJianBeiEffectMgr.new()
    end
    return __instance
end

function FangJianBeiEffectMgr:init()
	-- body
	self.m_effect = {}
	self.m_isInit = true
	self.m_buildDict = CCCommonUtilsForLua:getGroupByKey("miracle_buff");

	-- dump(self.m_buildDict, "FangJianBeiEffectMgr:init")
end

function FangJianBeiEffectMgr.purge()
    __instance = nil
end

function FangJianBeiEffectMgr:setNeedUpdate()
	self.m_needUpdate = true
end

function FangJianBeiEffectMgr:updateEffect()
	-- body

	if not self.m_isInit then
		self:init()
	end

	self.m_effect = {}
	self.m_needUpdate = false
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.m_nMiracleBuffLevel = playerInfo:getProperty("nMiracleBuffLevel")

	if not self.m_buildDict then
		return
	end

	for k,v in pairs(self.m_buildDict) do
        if v.type and v.type == "1" then -- type: 1 免费开启
            local isSelect = self.m_nMiracleBuffLevel == tonumber(v.order)

        	-- v.para = arr[tonumber(v.order)]
            if isSelect then
            	local buffNumArr = string.split(v.para, "|")
            	for k1,v2 in ipairs(buffNumArr) do
            		local numArr =  string.split(v2, ",")
			        local effectNum = 0
			        if numArr[2] then
			            effectNum =  tonumber(numArr[2])
			        end

			        if effectNum ~= 0 then
			        	effectIdArr = string.split(numArr[1], ";")
			        	for k3,v3 in ipairs(effectIdArr) do
		        			self:addEffectValueByNum(tonumber(v3), effectNum)
			        	end
			        end
            	end
        		
            	break
            end
        end
	end
	
	local luaEffectCtr = DataController.LuaEffectController
	luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.Fangjianbei,self.m_effect) 
end

function FangJianBeiEffectMgr:getEffectValueByNum(num)
	-- body
	-- return 1000

	local ret = 0
	
	if not self.m_isInit then
		self:init()
	end

	if self.m_needUpdate then
		self:updateEffect()
	end

	if not CCCommonUtilsForLua:isFunOpenByKey("miracle_buff") then -- 开关
		return 0
	end
	-- dump(self.m_effect,"--------FangJianBeiEffectMgr")
	
	if self.m_effect[num] then
		-- Dprint("FangJianBeiEffectMgr:  " .. num .. " - " .. self.m_effect[num])
		ret = self.m_effect[num]
	end
	-- Dprint("FangJianBeiEffectMgr:getEffectValueByNum:" ,num, ret)
	return ret
end

function FangJianBeiEffectMgr:addEffectValueByNum(effectId,num)
	-- body
	if self.m_effect[effectId] then
		self.m_effect[effectId] = self.m_effect[effectId] + num
	else
		self.m_effect[effectId] = num
	end
end