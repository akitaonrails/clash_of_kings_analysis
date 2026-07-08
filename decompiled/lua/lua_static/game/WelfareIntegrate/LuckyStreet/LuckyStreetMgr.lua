-- @Author:fenghaibin 
-- @Date: 2021-07-01
-- @Description: 好运街 信息管理类

local LuckyStreetMgr = class("LuckyStreetMgr")

local _instance = nil
function LuckyStreetMgr.getInstance()
    if not _instance then 
        _instance = LuckyStreetMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LuckyStreetMgr:purge()
    self.m_curData = nil
    self.m_curLibaoData = nil
end

function LuckyStreetMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function LuckyStreetMgr:checkOpen()
    if not isCrossServerNow() and self:isActFunOpen() and self:isResReady() 
    and ActivityController.getInstance():isActivityOpenWithTime(self:getActId()) then 
        if table.isNilOrEmpty(self.m_curData) then
            self:reqData()
        elseif self:checkCurLibaoTrigger() then
            return true
        end
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function LuckyStreetMgr:getTipsCount()
    return 0
end

-- 必须实现的函数，创建对应页面
function LuckyStreetMgr:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.LuckyStreet.LuckyStreetView"):create(viewSize)
    return view
end

-- 必须实现的函数
function LuckyStreetMgr:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActId(), "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "690191"
    end
    return getLang(nameStr)
end

-- 必须实现的函数
function LuckyStreetMgr:getObjIcon()
    local pic = "LuckyStreet_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setPosition(-5,0)
    end
    return tpic
end

function LuckyStreetMgr:getActId(  )
    return "57626"
end

function LuckyStreetMgr:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('lucky_street')
end

function LuckyStreetMgr:getViewKey()
    return 'integrateLuckyStreet'
end

-- 请求打开界面数据
function LuckyStreetMgr:reqData()
    utils.requestServer( 'lucky_street.data', nil, nil, function ( tbl )
        self.m_curData = tbl
        self:getEvent('refreshView'):emit(tbl)
	end )
end

function LuckyStreetMgr:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("LuckyStreet_face"))
end

function LuckyStreetMgr:pushUpdateTipCountMsg()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create(self:getViewKey()), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

function LuckyStreetMgr:checkCurLibaoTrigger()
    if not table.isNilOrEmpty(self.m_curData) then
        local result = self.m_curData.result
        local curTime = getTimeStamp() * 1000
        local info = table.find(result, function(cur)
            if cur.isTrigger == '1' and curTime < atoi(cur.giftEndTime)
            and cur.userBuyLimit ~= cur.userBuyNum  then
                return true
            else
                return false
            end
        end)
        if not table.isNilOrEmpty(info) then
            return true
        end
    end
    return false
end

function LuckyStreetMgr:setGroupData(tbl)
    if table.isNilOrEmpty(self.m_curData) then
        self:reqData()
        return
    end
    local result = self.m_curData.result
    local info, idx = table.find(result, function(cur)
        return cur.group == tbl.group
    end)
    if not table.isNilOrEmpty(info) then
        self.m_curData.result[idx] = tbl
    else
        table.insert(self.m_curData, tbl)
    end
end

return LuckyStreetMgr