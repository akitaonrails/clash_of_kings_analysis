-- 管理内城各建筑和npc位置,算是一个汇总,实际上新增的位置都应该加在这里,方便后人维护

local ImperialScenePosManager = class("ImperialScenePosManager")

local PosHandler = {}

local _instance = nil
function ImperialScenePosManager.getInstance()
    if _instance == nil then
        _instance = ImperialScenePosManager.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function ImperialScenePosManager:ctor()
	self:reset()
end

function ImperialScenePosManager:reset(  )
	self.RACE_TYPE = nil
end

function ImperialScenePosManager:purge()
    self:reset()
end

function ImperialScenePosManager:_accessMember( memName,value )
	local tv = self[memName]
	if not tv then
		tv = value
		self[memName] = tv
	end
	return tv
end

function ImperialScenePosManager:getPosition( methodName )
	if not self.RACE_TYPE then
		self.RACE_TYPE = CCCommonUtilsForLua:call("RACETYPE")
	end
	return PosHandler[methodName] and PosHandler[methodName](self,methodName) or {0,0}
end

PosHandler['BlackSmithBubble'] = function ( self,methodName )
	local tv = self:_accessMember(methodName,{
		[RACE_TYPE_LONG_YI] = {120,240},
		[RACE_TYPE_WEI_JING] = {125,245},
		[RACE_TYPE_DA_HE] = {150,235},
		[RACE_TYPE_HUA_XIA] = {150,240},
		[RACE_TYPE_ARAB] = {110,240},
	})
	return tv[self.RACE_TYPE]
end

PosHandler['DragonSoulChaserBubble'] = function ( self,methodName )
	-- 注,+号之前的位置是ImperialScene m_dragonCaveGlow位置
	local tv = self:_accessMember(methodName,{
		[RACE_TYPE_LONG_YI] = {2901 + (-100),1985 + 130},
		[RACE_TYPE_WEI_JING] = {2880 + (-80),2006 + 120},
		[RACE_TYPE_DA_HE] = {2983 + 260,1983 + 300},
		[RACE_TYPE_HUA_XIA] = {2908 + (-40),2181 + 120},
		[RACE_TYPE_ARAB] = {2689 + (-100),2177 + 120},
	})
	return tv[self.RACE_TYPE]
end

PosHandler['GoldBasinNpc'] = function ( self,methodName )
	local tv = self:_accessMember(methodName,{
		[RACE_TYPE_LONG_YI]     = {591,1438},
        [RACE_TYPE_WEI_JING]    = {933,992},
        [RACE_TYPE_DA_HE]       = {278,1705},
        [RACE_TYPE_HUA_XIA]     = {903,1607},
        [RACE_TYPE_ARAB]        = {775,1045},
	})
	return tv[self.RACE_TYPE]
end

PosHandler['RunBoatNpc'] = function ( self,methodName )
	local tv = self:_accessMember(methodName,{
		[RACE_TYPE_LONG_YI]     = {2800, 1550},
        [RACE_TYPE_WEI_JING]    = {2800, 1400},
        [RACE_TYPE_DA_HE]       = {3050, 1480},
        [RACE_TYPE_HUA_XIA]     = {2800, 1570},
        [RACE_TYPE_ARAB]        = {2800, 1570},
	})
	return tv[self.RACE_TYPE]
end

PosHandler['MerchanteBubble'] = function ( self,methodName )
	local tv = self:_accessMember(methodName,{
		[RACE_TYPE_LONG_YI] = {95,210},
		[RACE_TYPE_WEI_JING] = {95,200},
		[RACE_TYPE_DA_HE] = {95,190},
		[RACE_TYPE_HUA_XIA] = {75,150},
		[RACE_TYPE_ARAB] = {95,205},
	})
	return tv[self.RACE_TYPE]
end

PosHandler['ShipBubble'] = function ( self,methodName )
	local tv = self:_accessMember(methodName,{
		[RACE_TYPE_LONG_YI] = {1925,1850},
		[RACE_TYPE_WEI_JING] = {2300,1780},
		[RACE_TYPE_DA_HE] = {2408,1795},
		[RACE_TYPE_HUA_XIA] = {2216,1950},
		[RACE_TYPE_ARAB] = {1980,1950},
	})
	return tv[self.RACE_TYPE]
end

--雕像：排行榜
PosHandler['CavalryStatue1'] = function ( self,methodName )
	local tv = self:_accessMember(methodName,{
		[RACE_TYPE_LONG_YI] = {1372,1162},
		[RACE_TYPE_WEI_JING] = {2300,1780},
		[RACE_TYPE_DA_HE] = {2408,1795},
		[RACE_TYPE_HUA_XIA] = {736,1428},
		[RACE_TYPE_ARAB] = {954,1100},
	})
	return tv[self.RACE_TYPE]
end

--旗帜：抽卡
PosHandler['BuildFlagIcon'] = function ( self, methodName )
	local dt = 225*1.378+60
	local tv = self:_accessMember(methodName,{
		[RACE_TYPE_LONG_YI] = {132,742+dt},
		[RACE_TYPE_WEI_JING] = {9,698+dt},
		[RACE_TYPE_DA_HE] = {147, 674+dt-20},
		[RACE_TYPE_HUA_XIA] = {-481,659+dt},
		[RACE_TYPE_ARAB] = {-324,672+dt-60},
	})
	return tv[self.RACE_TYPE]
end

--酒馆
PosHandler['GoldBoxBubble'] = function ( self,methodName )
	local tv = self:_accessMember(methodName,{
		[RACE_TYPE_LONG_YI] = {95,250},
		[RACE_TYPE_WEI_JING] = {150,250},
		[RACE_TYPE_DA_HE] = {190,250},
		[RACE_TYPE_HUA_XIA] = {150,250},
		[RACE_TYPE_ARAB] = {150,250},
	})
	return tv[self.RACE_TYPE]
end

--天空之境
PosHandler['TheHeavenBubble'] = function ( self,methodName )
	local tv = self:_accessMember(methodName,{
		[RACE_TYPE_LONG_YI] = {150,250 + 1000 + 500 + 220},
		[RACE_TYPE_WEI_JING] = {30,250 + 1000 + 500 + 205},
		[RACE_TYPE_DA_HE] = {-400 + 50 + 30,250 + 1000 + 500 + 300 + 45},
		[RACE_TYPE_HUA_XIA] = {-400 - 50,250 + 1000 + 630},
		[RACE_TYPE_ARAB] = {0,250 + 1000 + 500},
	})
	return tv[self.RACE_TYPE]
end

-- 作坊
PosHandler['AlchemyWorkShopBubble'] = function ( self,methodName )
	local tv = self:_accessMember(methodName,{
		[RACE_TYPE_LONG_YI] = {3192 + 100,1193 + 245},
		[RACE_TYPE_WEI_JING] = {3173 + 100,1070 + 245},
		[RACE_TYPE_DA_HE] = {3174 + 100,782 + 245},
		[RACE_TYPE_HUA_XIA] = {3290 + 100,698 + 245},
		[RACE_TYPE_ARAB] = {2795 + 100,1309 + 245},
	})
	return tv[self.RACE_TYPE]
end


-- 客服中心
PosHandler['CustomerServiceCenter'] = function ( self,methodName )
	local tv = self:_accessMember(methodName,{
		[RACE_TYPE_LONG_YI] = {838 ,1334 + 120},
		[RACE_TYPE_WEI_JING] = {818 ,1122 + 120},
		[RACE_TYPE_DA_HE] = {1243,1219 + 120},
		[RACE_TYPE_HUA_XIA] = {365,1331 + 120},
		[RACE_TYPE_ARAB] = {468,1276 + 120},
	})
	return tv[self.RACE_TYPE]
end

return ImperialScenePosManager