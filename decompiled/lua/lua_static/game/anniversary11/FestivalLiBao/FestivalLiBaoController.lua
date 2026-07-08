-- 周年庆节日礼包-ctrl
local FestivalLiBaoController = class("FestivalLiBaoController")
local _instance = nil
function FestivalLiBaoController.getInstance()
	if _instance == nil then
		_instance = FestivalLiBaoController.new()
	end
	return _instance
end

function FestivalLiBaoController:ctor()
	self.activityId = "57734"
    self.m_data = {}
    self.m_endTime = 0
    self.availableGiftMap = {}
end

-- 必须实现的函数，按钮显示
function FestivalLiBaoController:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("festival_specialpack_b") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    local _giftList = self:getGiftList()
    open = open and (_giftList and #_giftList > 0)
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalLiBaoController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function FestivalLiBaoController:createView(viewSize)
    local view = Drequire("game.anniversary11.FestivalLiBao.FestivalLiBaoView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function FestivalLiBaoController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    local name = objName and getLang(objName) or ""
    return name
end

-- 必须实现的函数:图片
function FestivalLiBaoController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NAPack_face")
    local icon = "anni11_icon_57734.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function FestivalLiBaoController:getActDesc()
    local str = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "desc"))
    return str
end

function FestivalLiBaoController:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    if not self.isRequest then
        self.isRequest = true
        self:reqData(true)
        return 0
    end

    local _giftList = self:getGiftList()
    if #_giftList == 0 then
        return 0
    end
    local count = self.m_data.canReward == "1" and 1 or 0
    return count
end

function FestivalLiBaoController:checkOpenCokPayment()
    return true
end

local GiftShowType = 491
-- 获取礼包信息
function FestivalLiBaoController:getGiftList()
    local _gifts = LiBaoController.getInstance():getCurLiBaoMapInLua(GiftShowType)
    local _availableGifts = {}
    local _availableGiftMap = {}
    if _gifts and #_gifts > 0 then
        _availableGifts = _gifts
        for index, value in ipairs(_gifts) do
            _availableGiftMap[value.id] = value
        end
        table.sort(_availableGifts, function(a, b)
            return atoi(a.popup) < atoi(b.popup)
        end)
    end
    self.availableGiftMap = _availableGiftMap

    local _availableGiftIds = {}
    for index, value in ipairs(_availableGifts) do
        table.insert(_availableGiftIds, value.id)
    end
    return _availableGiftIds,_availableGifts
end

function FestivalLiBaoController:getGiftDataById(id)
    return self.availableGiftMap[id] or {}
end

function FestivalLiBaoController:reqData(upRptMain)
    local params = {{"activityId",CCString:create(self.activityId)}}
    utils.requestServer('festival_main.data', params, nil, function ( tbl )
        self:parseData(tbl,upRptMain)
        CCSafeNotificationCenter:postNotification("MSG_FESTIVALMAIN_DATA")
    end)
end

function FestivalLiBaoController:reqGetReward()
    local params = {{"activityId",CCString:create(self.activityId)}}
    utils.requestServer('festival_main.reward', params, nil, function ( tbl )
        if tbl.rewardArr then
            createTableFlyReward(tbl.rewardArr)
        end
        self:parseData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_FESTIVALMAIN_REWARD")
    end)
end

function FestivalLiBaoController:parseData(tbl,upRptMain)
    if tbl.endTime then
        self.m_endTime = tbl.endTime
    end
    if tbl.canReward then
        self.m_data.canReward = tbl.canReward
    end
    if tbl.rewardTime then
        self.m_data.rewardTime = tbl.rewardTime
    end
    if tbl.rewardId then
        self.m_data.rewardId = tbl.rewardId
    end
    self:pushUpdateTipCountMsg(upRptMain)
end

function FestivalLiBaoController:getInfo()
    return self.m_data
end

function FestivalLiBaoController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_A, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    end
end

return FestivalLiBaoController