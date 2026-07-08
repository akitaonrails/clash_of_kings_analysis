
local CarnivalPictureBookController = class("CarnivalPictureBookController")
local _instanceCarnivalPictureBookController = nil

function CarnivalPictureBookController.getInstance()
    if _instanceCarnivalPictureBookController == nil then
        _instanceCarnivalPictureBookController = CarnivalPictureBookController.new()
    end
    return _instanceCarnivalPictureBookController
end

function CarnivalPictureBookController:ctor(id)
    self.actId = id or "57637" --活动ID
    self.taskArray = {}
    self.pictureArray = {}
    self.pictureRewardArray = {}
    self.unlockItemId = ""
    self.unlockItemNum = 0
    self.sectionNum = 0
    self.unlockSectionNum = 0
    self.sectionReward = ""
    self.sectionRewardReceiveNum = 0
    self.bookRewardNum = 0
    self._acsRedPtCount = 0
    self.activityTimeStr = ""
    self.sectionProcess1 = 0
    self.sectionProcess2 = 0
    self.finishTaskNum = 0
    self.actEndTime = 0

    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
    local xmlData = string.split(para1,"|")
    self.pictureStr = {}
    for k, v in ipairs(xmlData) do
        local tbl = string.split(v, ";")
        table.insert(self.pictureStr, tbl[2])    
    end

    self.pictureDes = {}
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
    if not string.isNilOrEmpty(para2) then
        local xmlDataDes = string.split(para2,"|")
        for k, v in ipairs(xmlDataDes) do
            local tbl = string.split(v, ";")
            local tmpData = {
                title =  tbl[1],
                des = tbl[2],
            }
            table.insert(self.pictureDes, tmpData)    
        end
    end
end

-- 清理数据
function CarnivalPictureBookController:purge()
    self._acsRedPtCount = nil
    self.taskArray = nil
    self.pictureArray = nil
    self.pictureRewardArray = nil
    self.unlockItemId = nil
    self.unlockItemNum = nil
    self.sectionNum = nil
    self.unlockSectionNum = nil
    self.sectionReward = nil
    self.sectionRewardReceiveNum = nil
    self.bookRewardNum = nil
    self.sectionProcess1 = nil
    self.sectionProcess2 = nil
    self.finishTaskNum = nil
end

-- 请求打开界面数据
function CarnivalPictureBookController:reqData()
    utils.requestServer( 'festivalview.data', 
          {{"activityId",CCString:create(self.actId)}}, nil, function ( tbl )
            self:parseData(tbl)
            self:pushUpdateViewMsg(0)
            self:pushUpdateTipCountMsg()
      end )
end

function CarnivalPictureBookController:parseData(data)
    if data == nil then
        return
    end
    self.taskArray = data.taskArray or {}
    self.finishTaskNum = 0
    
    local xmlData = CCCommonUtilsForLua:getGroupByKey("group_task_task_info")
    if xmlData then
        for _, vv in ipairs(self.taskArray) do
            if atoi(vv.process) >= atoi(vv.targetNum) 
            and vv.finishCount == "0" then
                self.finishTaskNum = self.finishTaskNum + 1
            end
            for k, v in pairs(xmlData) do
                if v.id == vv.taskId then
                    vv.name = v.name
                    vv.task_go = v.task_go
                    vv.task_go_type = v.task_go_type
                    vv.task_type = v.task_type
                    break
                end
            end 
        end
    end

    self.unlockItemId = data.unlockItemId or ""
    self.unlockItemNum = atoi(data.unlockItemNum)
    self.sectionNum = atoi(data.sectionNum)
    self.unlockSectionNum = atoi(data.unlockSectionNum)
    self.sectionReward = data.sectionReward or ""
    self.sectionRewardReceiveNum = atoi(data.sectionRewardReceiveNum)
    self.pictureRewardArray = data.pictureRewardArray or {}
    self.pictureArray = data.pictureArray or {}
    for k, v in ipairs(self.pictureArray) do
        v.tips = self.pictureStr[k] or ""
    end
    self:setChangeValue()
end

function CarnivalPictureBookController:setChangeValue()
    self.bookRewardNum = 0
    self.sectionProcess1 = math.floor(self.unlockSectionNum/self.sectionNum)
    self.sectionProcess2 = self.unlockSectionNum % self.sectionNum
    for k, v in ipairs(self.pictureRewardArray) do
        if v.isReceive == "0" and self.sectionProcess1 >= k then
            self.bookRewardNum = self.bookRewardNum + 1
        end
    end
end

-- 请求领取奖励
function CarnivalPictureBookController:reqReward(type, index, taskId)
    utils.requestServer( 'festivalview.reward', 
          {{"activityId",CCString:create(self.actId)},
           {"rewardType",CCInteger:create(type)},
           {"index",CCInteger:create(index or 0)},
           {"taskId",CCString:create(taskId or "")}},
          nil, function ( tbl )
            if tbl.rewardArray then
                createTableFlyReward(tbl.rewardArray)
            end

            if type == 0 then -- 切片奖
                self.sectionRewardReceiveNum = 0
                self:pushUpdateViewMsg(1)
            elseif type == 1 then -- 整图奖
                for k, v in ipairs(self.pictureRewardArray) do
                    if k == index+1 then
                        v.isReceive = "1"
                        break
                    end
                end
                self.bookRewardNum = self.bookRewardNum - 1
                self:pushUpdateViewMsg(1)
            elseif type == 2 then -- 任务奖励
                self.finishTaskNum = self.finishTaskNum - 1
                for k, v in ipairs(self.taskArray) do
                    if taskId == v.taskId then
                        v.finishCount = "1"
                        break
                    end
                end
                self:pushUpdateViewMsg(2)
            end
            self:pushUpdateTipCountMsg()
      end )
end

function CarnivalPictureBookController:reqUnlockPicture()
    utils.requestServer("festivalview.unlockReward", {{"activityId",CCString:create(self.actId)}}, nil,function ( tbl )
        self.unlockSectionNum = atoi(tbl.unlockSectionNum)
        self.sectionRewardReceiveNum = self.sectionRewardReceiveNum + 1
        self:setChangeValue()
        self:pushUpdateViewMsg(3)
        self:pushUpdateTipCountMsg()
    end)
end

function CarnivalPictureBookController:pushUpdateViewMsg(type)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(type), "type")
    CCSafeNotificationCenter:call("postNotification", "CarnivalPictureBook:update", dict)
end

function CarnivalPictureBookController:onPushTaskFinish(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.finishTaskNum then
        self.finishTaskNum = atoi(tbl.finishTaskNum)
        self:pushUpdateTipCountMsg()
    end
end

function CarnivalPictureBookController:pushUpdateTipCountMsg()
    if self.finishTaskNum > 0 or self.sectionRewardReceiveNum > 0 or self.bookRewardNum > 0 then
        self._acsRedPtCount = 1
    else
        self._acsRedPtCount = 0
    end
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("CarnivalPictureBook"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

function CarnivalPictureBookController:isFinishAll()
    return self.sectionProcess1 >= #self.pictureArray
end

function CarnivalPictureBookController:canLockPic()
    local canlock = true
    local now = WorldController:call("getInstance"):call("getTime")
    local index = 0
    for k, v in ipairs(self.pictureArray) do
        if now >= tonumber(v.nextUnLockPictureTime) then
            index = k
        end
    end
    if self.sectionProcess2 == 0 and self.sectionProcess1 >= index then
        canlock = false
    end
    return canlock
end

-- 函数必须存在，依赖返回的值来判定是否开启
function CarnivalPictureBookController:checkOpen()
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("picture_book") then 
        local obj = ActivityController:call("getActObj", self.actId) 
        local nowtime = tonumber(GlobalData:call("getWorldTime"))       
		if obj then
			local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
            self.actEndTime = eT
            local sTstr = os.date("%Y.%m.%d %H:%M:%S",tonumber(sT))
            local eTstr = os.date("%Y.%m.%d %H:%M:%S",tonumber(eT))
            self.activityTimeStr = sTstr .. " ~ " .. eTstr

    		if nowtime >= sT  and nowtime < eT then    
                if not self.m_hadReqInCheckOpen then
                    self.m_hadReqInCheckOpen = true
                    self:reqData()            
                end            
                return true                
			end
        end
    end
    return false
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function CarnivalPictureBookController:getTipsCount()
    return self._acsRedPtCount or 0
end

-- 必须实现的函数，创建对应页面
function CarnivalPictureBookController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookView"):create(viewSize)
    return view
end

-- 必须实现的函数
function CarnivalPictureBookController:getObjName()
    return getLang("52246921")
end

-- 必须实现的函数
function CarnivalPictureBookController:getObjIcon()
    CCLoadSprite:call("doResourceByCommonIndex", 500, true)
    CCLoadSprite:call("loadDynamicResourceByName", "57637_face")
    local pic = "57637_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setScale(0.9)
        tpic:setPosition(-5,0)
    end
    return tpic
end

return CarnivalPictureBookController


