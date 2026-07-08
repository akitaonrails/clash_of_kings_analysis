-- @Author:fenghaibin 
-- @Date: 2020-12-17
-- @Description: 自选礼包活动 信息管理类

local superClass = require("game.controller.KpiActMgr")
local OptionalLibaoMgr = class("OptionalLibaoMgr",superClass)

local _instance = nil
function OptionalLibaoMgr.getInstance()
    if _instance == nil then
        _instance = OptionalLibaoMgr.new("57587","OptionalLibao_face","diy_exchange")
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

local CHOOSE_NUM = 4
function OptionalLibaoMgr:reset(  )
    self.m_openFlag = nil
    self.m_curData = nil
    self.m_localBoxData = nil
end

function OptionalLibaoMgr:getInitViewEventEvent()
    local initViewEvent = self.m_initViewEvent
    if not initViewEvent then
        initViewEvent = utils.getEventClass():create()
        self.m_initViewEvent = initViewEvent
    end
    return initViewEvent
end

function OptionalLibaoMgr:getRefreshViewEvent()
    local refrehViewEvent = self.m_refrehViewEvent
    if not refrehViewEvent then
        refrehViewEvent = utils.getEventClass():create()
        self.m_refrehViewEvent = refrehViewEvent
    end
    return refrehViewEvent
end

function OptionalLibaoMgr:reqData( isRefresh )
    utils.requestServer("festivalview.data",
    {{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData = tbl
        self:parseData()
        if isRefresh then
            self:getRefreshViewEvent():emit()
        else
            self:getInitViewEventEvent():emit(tbl)
        end
    end)
end

function OptionalLibaoMgr:reqResetData( exchangeId, params )
    local info = self:getInfoByLibaoId(exchangeId)
    utils.requestServer("festivalview.reset",
    {{"activityId", CCString:create(self:getActId())},
    {"type", CCInteger:create(info.type)},
    {"level", CCInteger:create(info.level)},
    {"userItem1", CCString:create(params[1])},
    {"userItem2", CCString:create(params[2])},
    {"userItem3", CCString:create(params[3])},
    {"userItem4", CCString:create(params[4])},},nil,function ( tbl )
        local result = tbl.result
        if string.isNilOrEmpty(result) or result=='0' then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("682116"))
        end
    end)
end

function OptionalLibaoMgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end 
    local infoArray = self.m_curData.infoArray
    local infoTypeArray = {}
    if not table.isNilOrEmpty(infoArray) then
        for _,v in ipairs(infoArray) do
            local typeTmp = v.type
            local typeInfo = infoTypeArray[typeTmp]
            if table.isNilOrEmpty(typeInfo) then
                typeInfo = table.findAll(infoArray, function(cur)
                    return cur.type == typeTmp
                end)
                table.sort(typeInfo, function(a, b)
                    return atoi(a.level) < atoi(b.level)
                end)
                infoTypeArray[typeTmp] = typeInfo
            end
        end
    end
    self.m_infoTypeArray = infoTypeArray
end

function OptionalLibaoMgr:getBoxInfoByType( type )
    return self.m_infoTypeArray and self.m_infoTypeArray[type] or {}
end

function OptionalLibaoMgr:getLocalBoxData( type, idx )
    return self.m_localBoxData and self.m_localBoxData[type] and self.m_localBoxData[type][idx] or {}
end

function OptionalLibaoMgr:setLocalBoxData( type, idx, data, exchangeId )
    self.m_localBoxData = self.m_localBoxData or {}
    self.m_localBoxData[type] = self.m_localBoxData[type] or {}
    self.m_localBoxData[type][idx] = data

    if #data == CHOOSE_NUM then
        local isHaveNotChoose = false
        for i = 1, CHOOSE_NUM do
            if table.isNilOrEmpty(data[i]) then
                isHaveNotChoose = true
            end
        end
        if not isHaveNotChoose then
            local params = {}
            for i = 1, CHOOSE_NUM do
                local tmpItemData = table.concat({data[i][1], ';', data[i][2]})
                table.insert(params, tmpItemData)
            end

            self:reqResetData(exchangeId, params)
        end
    end
end

function OptionalLibaoMgr:getInfoByLibaoId(id)
    local info = table.find(self.m_curData.infoArray, function(cur)
        return cur.exchangeId == id
    end)
    return info
end

function OptionalLibaoMgr:getCurrentData( key )
    if key then
        return self.m_curData and self.m_curData[key]
    end
    return self.m_curData
end

function OptionalLibaoMgr:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if self:isResReady(  ) then
            view = Drequire("game.activity.OptionalLibao.OptionalLibaoView"):create()
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function OptionalLibaoMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

return OptionalLibaoMgr
