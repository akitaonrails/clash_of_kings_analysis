local groupActCell = class("groupActCell", function ()
    return PopupBaseView:call("create")
end)
groupActCell.__index = groupActCell

local repayId = "9012501"
-------------------------------------------- activityCell Start --------------------------------------------
local function getActObjState(actObj)
    if actObj.getCurActivityStageAndLeftTime then
        return actObj:getCurActivityStageAndLeftTime()
    else
        local tbl = actObj:call("getCurActivityStageAndLeftTime")
        return tbl.curStage, tbl.curStageLeftTime
    end
end

local activityCell = class("activityCell", function()
    return CCTableViewCell:new()
end)
local activityCellSize = cc.size(538, 180)
function activityCell:create(param)
    --初始化界面
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
-- ActivityGroupActCell.ccbi
-- ActivityGroupActView.ccbi
    ccbiURL = "ccbi/ActivityGroupActCell.ccbi"
    self.m_bIsPad = m_bIsPad
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        print("ActivityBankView loadccb error")
        return false
    end
    self:setContentSize(activityCellSize)
    self:addChild(nodeccb)
    self.iconSize = self.m_iconSize:getContentSize()

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    nodeccb:registerScriptHandler(onNodeEvent)

    self:refresh(param)
    return self
end

function activityCell:refresh(param)
    -- dump(param, " activityCell:refresh( param is: ")
    self.id = param.itemData
    local frame = nil
    if self.id ~= repayId then
        self.actObj = ActivityController:call("getActObj", self.id)
        -- 名称
        self.m_nameTTF:setString(self.actObj:getProperty("name"))
        frame = self.actObj:getAdFrame()
    else
        self.actObj = nil
        self.m_nameTTF:setString(getLang("152254"))
        frame = CCLoadSprite:call("getSF", "9012501_pic.png")
        self.m_endTime = GlobalDataCtr.changeTime(RepayController.getInstance().m_endTime)
    end

    if not frame then
        callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 506, true)
        frame = CCLoadSprite:call("getSF", "activity_ad_beiyong.png")
    end

    self.m_icon:setSpriteFrame(frame)

    local frame = self.m_icon:getSpriteFrame()
    local rote = frame:isRotated()
    local oriRect = frame:getRect()

    local posOffsetX = tonumber(CCCommonUtilsForLua:getPropById(self.id, "merge_posX")) or 0
    local posOffsetY = tonumber(CCCommonUtilsForLua:getPropById(self.id, "merge_posY")) or 0
    local mFP = tonumber(CCCommonUtilsForLua:getPropById(self.id, "merge_flip")) or 0

    local posx = oriRect.x
    local posy = oriRect.y
    local scale = 1
    local showSize = cc.size(self.iconSize.width, self.iconSize.height)
    if oriRect.width < showSize.width or oriRect.height < showSize.height then
        scale = math.max(showSize.height/oriRect.height, showSize.width/oriRect.width)
        showSize = cc.size(showSize.width/scale, showSize.height/scale)
    end
    local offsetWidth = oriRect.width - showSize.width
    local offsetHeight = oriRect.height - showSize.height
    if posOffsetX == 0 and posOffsetY == 0 then
        if rote then
            posx = posx + (offsetWidth) * 0.5
            posy = posy + (offsetHeight) * 0.5
        else
            posy = posy + (offsetWidth) * 0.5
            posx = posx + (offsetHeight) * 0.5
        end
    else
        if rote == false then
            posx = posx + posOffsetX
            posy = posy + posOffsetY
        else
            posx = posx + offsetHeight - posOffsetY
            posy = posy + posOffsetX
        end
    end

    self.m_icon:setTextureRect(cc.rect(posx, posy, showSize.width, showSize.height), rote, showSize)
    self.m_icon:setPositionY(-3)
    self.m_icon:setScale(scale)
    self:update(0)
end

function activityCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end
function activityCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function activityCell:update(dt)
    if self.actObj then
        local label = self.actObj:call("getGameTickStr")
        self.m_timeLabel:setString(label)

        local stage, leftTime = getActObjState(self.actObj)
        if stage == ActivityStage.ActivityStage_Preparing then
            self.m_timeLabel:setColor(cc.c3b(155,150,146))
        elseif stage == ActivityStage.ActivityStage_Running then
            self.m_timeLabel:setColor(cc.c3b(93,207,0))
        else
            self.m_timeLabel:setColor(cc.c3b(255,150,0))
        end
    else
        -- 累充特殊处理
        -- self.m_timeLabel:setString(getLang("152254"))
        local lastTime = self.m_endTime - getWorldTime()
        if lastTime > 0 then
            self.m_timeLabel:setString(format_time(lastTime))
            self.m_timeLabel:setColor(cc.c3b(93,207,0))
        else
            self.m_timeLabel:setString("")
        end
    end
end
-------------------------------------------- activityCell End --------------------------------------------


function groupActCell:ctor( id )
    self.m_id = tostring(id)
end

function groupActCell.create( id )
    local ret = groupActCell.new(id)
    if ret:initView() ~= true then
        ret = nil
    end
    return ret
end

function groupActCell:initView()
    if self:init(true, 0) == false then
        -- dump("groupActCell init error")
        return false    
    end

    self:setHDPanelFlag(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 310, true)
    CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")

    local size = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(size)
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/ActivityGroupActView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        -- dump("groupActCell loadccb error")
        return false
    end
    self:addChild(nodeccb)

    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self.m_mainNode:setScale(2)
    end

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    nodeccb:registerScriptHandler(onNodeEvent)

    local layer = cc.Layer:create()
    nodeccb:addChild(layer, -1)
    self.startTouchPt = cc.p(0, 0)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    layer:registerScriptTouchHandler(touchHandle)
    layer:setTouchEnabled(true)
    layer:setSwallowsTouches(false)
    local name = CCCommonUtilsForLua:call("getNameById", self.m_id)
    self.m_titleLabel:setString(name)

    self:initActivitList()
    self:initDownRes()
    return true
end

function groupActCell:onTouchBegan( x, y )
    self.startTouchPt = cc.p(x, y)
    if isTouchInside(self.m_touchNode, x, y) then
        return false
    end
    return true
end

function groupActCell:onTouchEnded( x, y )
    if isTouchInside(self.m_touchNode, x, y) then
        return 
    end

    local dis = 10
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        dis = 20
    end
    if cc.pGetDistance(self.startTouchPt, cc.p(x, y)) > dis then
        return
    end

    self:call("closeSelf")
end

function groupActCell:onCloseBtnClick(  )
    self:call("closeSelf")
end

function groupActCell:initActivitList()
    -- m_contentNode
    local activityStr = CCCommonUtilsForLua:getPropById(self.m_id, "gear1")
    local activityList = string.split(activityStr, ";")
    self.activityList = {}

    -- 获取已有活动数据并排序
    local tmpList = {}
    for key, id in pairs(activityList) do
        if id == repayId then
            if RepayController.getInstance and RepayController.getInstance().m_giftType == 4 then
                self.activityList[#self.activityList+1] = id
                local m_endTime = GlobalDataCtr.changeTime(RepayController.getInstance().m_endTime)
                local offTime = m_endTime - getWorldTime()
                local curStage = 1
                if offTime <= 0 then
                    offTime = 0
                    curStage = 3
                end
                local tbl = {curStage = curStage, curStageLeftTime = offTime}
                tmpList[id] = tbl
            end
        else
            local actObj = ActivityController:call("getActObj", id)
            if actObj then
                self.activityList[#self.activityList+1] = id
                local curStage, leftTime = getActObjState(actObj)
                tmpList[id] = {curStage = curStage, curStageLeftTime = leftTime}
            end
        end
    end

    table.sort(self.activityList, function(a, b)
            if tmpList[a].curStage == tmpList[b].curStage then
                return tmpList[a].curStageLeftTime < tmpList[b].curStageLeftTime
            else
                return tmpList[a].curStage < tmpList[b].curStage
            end
        end)

    if self.m_activitViewList then
        self.m_activitViewList:reloadData()
    else
        local listViewSize = self.m_contentNode:getContentSize()

        local function createFunc(index)
            local item = activityCell.new()
            return item:create({
                viewSize = listViewSize,
                itemData = self.activityList[index+1],
            })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.activityList[index + 1],
                })
        end

        local function numFunc()
            return #self.activityList
        end

        local function _touchFunc(cell)
            if cell.id then
                if cell.id == repayId then
                    self:call("closeSelf")
                    RepayController.getInstance():fireEvent("RepayViewCreate")
                else
                    self:call("closeSelf")
                    -- ActivityController:call("shouActUIById", cell.id)
                    ActivityController.getInstance():shouActUIById(cell.id)
                end
            end
        end

        self.m_activitViewList = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            touchFunc = _touchFunc,
            numFunc     = numFunc,
            cellSize    = activityCellSize,
        })

        self.m_contentNode:addChild(self.m_activitViewList)
        self.listViewSize = listViewSize
    end
end

function groupActCell:initDownRes()
    if not self.upResInit then
        CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")
        local ret = CCLoadSprite:call("getSF", "activity_merge_head.png")
        if ret then
            self.m_headIcon:setSpriteFrame(ret)
            self.upResInit = true
        end
    end
end

function groupActCell:onEnter()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 3, false)
end

function groupActCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function groupActCell:update()
    self:initDownRes()
end

return groupActCell