local SBFMQueueCell = class("SBFMQueueCell", cc.Layer)

function SBFMQueueCell:create(uuid)
    local cell = SBFMQueueCell.new(uuid)
    Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMQueueCell_ui"):create(cell, 0)
    if cell:initCell() then
        return cell
    end
end

function SBFMQueueCell:ctor(uuid)
    self.uuid = uuid
    self.ctrl = SBFMController.getInstance()
end

-- 1 返回 加速
-- 2 集结 查看
-- 3 驻守 返回
-- 4 行军  加速
-- 5 进攻中

local buttonName = {
    ["1"] = getLang("104903"),
    ["2"] = getLang("115137"),
    ["3"] = getLang("132169"),
    ["4"] = getLang("104903"),
    ["5"] = getLang("132169")
}
function SBFMQueueCell:getMarchState(marchInfo)
    if marchInfo.marchType == 6 then
        return "2"
    else
        if marchInfo:isOccupy() then
            return "3"
        end

        if marchInfo:isBack() then
            return "1"
        end
    end

    return "4"
end

function SBFMQueueCell:updateButtonText(marchInfo)
    local state = self:getMarchState(marchInfo)
    local name = buttonName[state]
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cdBtn, name) -- 115137=查看
end

function SBFMQueueCell:initCell()
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    if not marchInfo then
        return false
    end

    registerTouchHandler(self)

    self:updateButtonText(marchInfo)

    local size = self.ui.m_bar:getContentSize()
    self.sfName = marchInfo.marchType == 6 and "exp_progress.png" or "cd_bar1.png"
    local sf = CCLoadSprite:call("loadResource", self.sfName)
    self.ui.m_bar:setSpriteFrame(sf)
    self.ui.m_bar:setContentSize(size)

    self.ui.m_cdBtn:setVisible(true)

    if marchInfo.newGeneralList and marchInfo.newGeneralList then
        local heroInfo = marchInfo.newGeneralList[1]
        if heroInfo and heroInfo.generalId ~= "" then
            self.ui.m_icon:setVisible(true)

            local headName = self:getPosterPic(heroInfo.generalId)

            local frame = CCLoadSprite:call("getSF", headName)
            if frame then
                self.ui.sphead:setSpriteFrame(frame)
            end
            CCCommonUtilsForLua:setSpriteMaxSize(self.ui.sphead, 40, true)
        end
    end

    return true
end

function SBFMQueueCell:getPosterPic(pic_id_1)
    local pic = CCCommonUtilsForLua:getPropById(pic_id_1, "pic")
    return pic .. ".png"
end

function SBFMQueueCell:updateMarchHead(marchInfo)
    if marchInfo.newGeneralList and marchInfo.newGeneralList then
        local heroInfo = marchInfo.newGeneralList[1]
        if heroInfo and heroInfo.generalId ~= "" then
            local headName = self:getPosterPic(heroInfo.generalId)
            local frame = CCLoadSprite:call("getSF", headName)
            if frame then
                self.ui.sphead:setSpriteFrame(frame)
            end
            CCCommonUtilsForLua:setSpriteMaxSize(self.ui.sphead, 40, true)
        end
    end
end

function SBFMQueueCell:update(dt)
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    if not marchInfo then
        return
    end

    local now = WorldController:call("getTime")

    local startTime = 0
    local endTime = 0

    local isBarView = true
    if marchInfo.marchType == 6 then
        local nowTime = getTimeStamp()
        if nowTime < marchInfo.waitTime then
            startTime = startTime
            endTime = marchInfo.waitTime
        else
            startTime = marchInfo.startTime
            endTime = marchInfo.endTime
        end
    else
        if marchInfo.tmpPointId > 0 then
            startTime = marchInfo.obtainStartTime
            endTime = marchInfo.obtainEndTime
        else
            startTime = marchInfo.startTime
            endTime = marchInfo.endTime
        end
    end

    if marchInfo:isOccupy() then
        isBarView = false
    end

    self:updateButtonText(marchInfo)

    local leftTime = endTime - now
    leftTime = leftTime > 0 and leftTime or 0

    local totalTime = endTime - startTime
    local scale = 1 - leftTime / totalTime

    local viewTime = format_time_q(leftTime / 1000)
    scale = scale < 1 and scale or 1
    self.ui.m_bar:setScaleX(scale)
    self.ui.m_bar:setVisible(isBarView)
    local temp = ""

    if marchInfo.marchType == 6 then
        temp = getLang("115136")
    else
        if marchInfo:isBack() then
            temp = getLang("132169")
        elseif marchInfo:isOccupy() then
            temp = getLang("165279")
            --self.ui.m_timeLabel:setVisible(false)

            local m_tagMarchData = SBFMController.getInstance():getMarchInfo(marchInfo.targetUuid)

            if m_tagMarchData then
                local x, y = m_tagMarchData:getLocation()

                if x and y then
                    local point = WorldController:call("getTilePointByViewPoint", ccp(x, y))
                    viewTime = getLang("113104", tostring(math.floor(point.x)), tostring(math.floor(point.y)))
                else
                    viewTime = ""
                end
            else
                viewTime =
                    getLang(
                    "113104",
                    tostring(math.floor(marchInfo.endPoint.x)),
                    tostring(math.floor(marchInfo.endPoint.y))
                )
            end
        else
            temp =
                getLang(
                "108740",
                tostring(math.floor(marchInfo.endPoint.x)),
                tostring(math.floor(marchInfo.endPoint.y))
            )
        end
    end

    self.ui.m_nameLabel:setString(temp)
    self.ui.m_timeLabel:setString(viewTime)
    self:updateMarchHead(marchInfo)
end

function SBFMQueueCell:onEnter()
    self:update(0)
    local function update(dt)
        self:update(dt)
    end
    self.entry = scheduleLuaScriptFunc(self, self.update)
end

function SBFMQueueCell:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function SBFMQueueCell:onTouchBegan(x, y)
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId == SCENE_ID_WORLD then
        if isTouchInside(self.ui.m_bg, x, y) and self:isVisible(true) then
            return true
        end
    end
end

function SBFMQueueCell:onTouchEnded(x, y)
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    if not marchInfo then
        return
    end

    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId == SCENE_ID_WORLD then
        local marchInfo = self.ctrl:getMarchInfo(self.uuid)
        local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
        if marchInfo.tmpPointId > 0 then
            WorldController:call("getInstance"):setProperty("openTargetIndex", marchInfo.tmpPointId)
            local point = WorldController:call("getPointByIndex", marchInfo.tmpPointId)
            WorldMapView:call("gotoTilePoint1", point, selfServerId)
        elseif marchInfo:isOccupy() then
            -- body
            local m_tagMarchData = SBFMController.getInstance():getMarchInfo(marchInfo.targetUuid)
            local point = marchInfo.endPoint
            if m_tagMarchData then
                local x, y = m_tagMarchData:getLocation()

                if x and y then
                    point = WorldController:call("getTilePointByViewPoint", ccp(x, y))
                    WorldMapView:call("gotoTilePoint1", point, selfServerId)
                end
            end
        else
            local x, y = marchInfo:getMarchNodePos()
            if x and y then
                local point = WorldController:call("getTilePointByViewPoint", ccp(x, y))
                WorldMapView:call("gotoTilePoint1", point, selfServerId)
                self.ctrl:showTroopInfo(marchInfo.uuid)
                self.ctrl.followMarchId = marchInfo.uuid
            else
                local endPoint = marchInfo.endPoint
                if endPoint then
                    WorldMapView:call("gotoTilePoint1", endPoint, selfServerId)
                end
            end
        end
    end
end

-- 1 返回 加速
-- 2 集结 查看
-- 3 驻守 返回
-- 4 行军  加速
--exp_progress
function SBFMQueueCell:onCDClick()
    local marchInfo = self.ctrl:getMarchInfo(self.uuid)
    if not marchInfo then
        return
    end

    local state = self:getMarchState(marchInfo)

    if state == "2" then --发起集结
        if marchInfo.teamType == 3 or marchInfo.teamType == 4 then
            local data = {}
            data.teamId = marchInfo.teamId
            -- data.isMoveTag =  marchInfo.teamType == 3 or true and false
            data.isMoveTag = true
            local warCtl = require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
            warCtl:openSkyCampWarDetailView(data)
        else
            local warCtl = require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
            warCtl:openSkyCampWarView()
        end
    else
        if state == "3" then --召回
            -- SBFMController.getInstance():recall(marchUuid)
            if marchInfo:isOccupy() then
                if marchInfo.marchType == 2 and (marchInfo.teamType == 3 or marchInfo.teamType == 4) then
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("165095")) -- 正在进攻中的攻城车和集结不能遣返
                else
                    SBFMController.getInstance():recall(marchInfo.uuid)
                end
            else
                local marchUuid = marchInfo.uuid
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(marchUuid), "uuid")
                local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_SKYMINEESCORT_CANCEL, dict)
                PopupViewController:addPopupInView(view)
            end
        elseif state == "1" or state == "4" then
            local startTime = GlobalData:call("changeTime", marchInfo.startTime / 1000)
            local endTime = GlobalData:call("changeTime", marchInfo.endTime / 1000)

            local dict = CCDictionary:create()
            dict:setObject(CCString:create("UseCDToolView"), "name")
            dict:setObject(CCString:create(marchInfo.uuid), "uuid")
            dict:setObject(CCString:create("-3"), "qid")
            dict:setObject(CCString:create("1"), "timeFlag")
            dict:setObject(CCString:create(tostring(startTime)), "startTime")
            dict:setObject(CCString:create(tostring(endTime)), "endTime")
            LuaController:call("openPopViewInLua", dict)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", "数据异常,请高呼你相信光嘛")
        end
    end
end

return SBFMQueueCell
