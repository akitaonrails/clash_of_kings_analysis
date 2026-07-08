local integrateMonthCardController = class("integrateMonthCardController")
integrateMonthCardController.__index = integrateMonthCardController

function integrateMonthCardController:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "ArtUseResNew_face")
    return self
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateMonthCardController:checkOpen()
    return true and (not CCCommonUtilsForLua:isFunOpenByKey("KPICenter"))
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateMonthCardController:getTipsCount()
    local count = self:getNotAcceptedGoodsCount()
    return count
end

function  integrateMonthCardController:getNotAcceptedGoodsCount( )
	-- dump("integrateMonthCardController:getNotAcceptedGoodsCount")
	local new_weeklycard = CCCommonUtilsForLua:isFunOpenByKey("new_weeklycard")
	if new_weeklycard then
	        -- 新版开关
	        local monthCardList = MonthCardController.getInstance():getGroupMonthCardList()
	        self.monthCardList = monthCardList
	else
	        local monthCardList = MonthCardController.getInstance():getMonthCardList()
	        local monthExchangeList = LiBaoController.getInstance():getExchangeItemByType("5")
	        self.monthCardList = {}
	        for key, monthInfo in pairs(monthExchangeList) do
	            if monthCardList[monthInfo.id] then
	                self.monthCardList[#self.monthCardList + 1] = monthInfo
	            else
	                -- monthcard
	                dump("monthcard LiBao id["..monthInfo.id.."] is not exit ")
	            end
	        end
	end

	local count = 0
	for k, v in pairs(self.monthCardList) do 
		if v.canReward and not v.mAccepted then
			if v.data[1] and v.data[1].monthData.mItemId == SPECIAL_MONTH_CARD_ID_QJS then 
				
			else
				count = count + 1
			end
		end
	end
	return count
end

-- 必须实现的函数，创建对应页面
function integrateMonthCardController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.monthCard.integrateMonthCardView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateMonthCardController:getObjName()
    return getLang("101281")
end

-- 必须实现的函数
function integrateMonthCardController:getObjIcon()
    local pic = "monthcard_icon.png"
	local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return integrateMonthCardController

