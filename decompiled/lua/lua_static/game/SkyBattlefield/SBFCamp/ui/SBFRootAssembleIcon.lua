local SBFRootAssembleIcon = class("SBFRootAssembleIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

local SkyBattlefieldController =
    require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
local SkyCampWarController =
    require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
local ccud = cc.UserDefault:getInstance()

function SBFRootAssembleIcon.create(nodeSize, contentSize)
    local view = SBFRootAssembleIcon.new(nodeSize)
    CCLoadSprite:call("loadDynamicResourceByName", "skyGuide_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face2")
    Drequire("game.SkyBattlefield.SBFCamp.ui.SBFRootAssembleIcon_ui"):create(view, 0)

    if view:initView(nodeSize, contentSize) then
        return view
    end

    return false
end

function SBFRootAssembleIcon:initView(nodeSize, contentSize)
    self:setContentSize(nodeSize)

    self.ui.m_pLabelTittle:setString(getLang("52661239"))

    self.isViewbutton = false

    self.isAction = false

    self.ui.m_pNodeButton:setScaleX(0)

    self.carAbssembleTime = 0 -- 矿车集结时间
    self.gateAssembleTime = 0 -- 城门集结时间

    self.carLang = ""
    self.gateLang = ""

    self.carPos = cc.p(self.ui.m_pNodeNpc1:getPosition())
    self.gatePos = cc.p(self.ui.m_pNodeNpc2:getPosition())

    -- -- 背景
    self.ui.m_pLabelName1:setString(getLang("360478"))
    self.ui.m_pLabelName2:setString(getLang("360477"))

    self.sceneId = SceneController:call("getCurrentSceneId")
    if self.sceneId == SCENE_ID_MAIN then
        self:setVisible(false)
    end

    if SkyBattlefieldController.currentStage ~= SkyStageType.SKY_WAR then
        self:setVisible(false)
    end
    return true
end

function SBFRootAssembleIcon:onEnter()
    gNotifierCenter:listen("SkyRootAssembleIcon_view", self.updateView, self)
end

function SBFRootAssembleIcon:onExit()
    gNotifierCenter:ignore("SkyRootAssembleIcon_view", self.updateView, self)
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function SBFRootAssembleIcon:onSceneChanged(sceneId)
    self.sceneId = sceneId
    self:updateView()
end

function SBFRootAssembleIcon:updateView()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end

    if self.sceneId == SCENE_ID_MAIN then
        self:setVisible(false)
        return
    end

    if SkyBattlefieldController.currentStage ~= SkyStageType.SKY_WAR then
        self:setVisible(false)
        return
    end

    self.carAbssembleTime = 0
    self.gateAssembleTime = 0
    self.carLang = ""
    self.gateLang = ""

    self.ui.m_pLabelName1:setString("")
    self.ui.m_pLabelName2:setString("")

    self.ui.m_pNodeNpc1:setPosition(self.carPos)
    self.ui.m_pNodeNpc2:setPosition(self.gatePos)

    local arr = SBFMController.getInstance().root_march_arr

    if next(arr) ~= nil then
        if arr["3"] then
            self.carInfo = {}
            self.carInfo.state = 0
            self.carInfo.data = arr["3"] --去矿车的集结
        end

        if arr["4"] then
            self.cityInfo = {}
            self.cityInfo.state = 0
            self.cityInfo.data = arr["4"]
        --去城市的集结
        end
        self:setIconState()
    else
        self:setVisible(false)
    end
end

--或者显示时间
function SBFRootAssembleIcon:getViewTiem(info, node)
    local nowTime = WorldController:call("getTime")
    local data = info.data
    node:setVisible(true)
    if tonumber(data.waitTime) > 0 and math.floor((tonumber(data.waitTime - nowTime) / 1000)) > 0 then
        info.state = 1
        return math.floor((tonumber(data.waitTime - nowTime) / 1000)), "115130"
    end

    if tonumber(data.createTime) > 0 and math.floor((tonumber(data.createTime - nowTime) / 1000)) > 0 then
        info.state = 2
        return math.floor((tonumber(data.createTime - nowTime) / 1000)), ""
    end
    node:setVisible(false)
    info.state = 3, ""
    return 0, ""
end

function SBFRootAssembleIcon:registerUpdate()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    self.entry =
        tonumber(
        self:getScheduler():scheduleScriptFunc(
            function(dt)
                self:updateTime(dt)
            end,
            1,
            false
        )
    )
    self:updateTime(0)
end

function SBFRootAssembleIcon:setIconState()
    self.ui.m_pNodeNpc1:setVisible(false)
    self.ui.m_pNodeNpc2:setVisible(false)
    if self.carInfo then
        self.carAbssembleTime, self.carLang = self:getViewTiem(self.carInfo, self.ui.m_pNodeNpc1)
    end

    if self.cityInfo then
        self.gateAssembleTime, self.gateLang = self:getViewTiem(self.cityInfo, self.ui.m_pNodeNpc2)
    end

    if self.carAbssembleTime > 0 or self.gateAssembleTime > 0 then --开启计时器
        self:registerUpdate()
        self:setVisible(true)
        self.ui.m_pNodeNpc1:setVisible(self.carAbssembleTime > 0 and true or false)
        self.ui.m_pNodeNpc2:setVisible(self.gateAssembleTime > 0 and true or false)
        if self.carAbssembleTime == 0 then
            self.ui.m_pNodeNpc2:setPosition(self.carPos)
        end
    else
        --暂停计时器
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
        self:setVisible(false)
    end
end

function SBFRootAssembleIcon:updateTime(dt)
    if self.carAbssembleTime > 0 then
        self.carAbssembleTime = self.carAbssembleTime - 1

        if self.carLang ~= "" then
            self.ui.m_pLabelName1:setString(getLang(self.carLang, CC_SECTOA(self.carAbssembleTime)))
        else
            self.ui.m_pLabelName1:setString(CC_SECTOA(self.carAbssembleTime))
        end
        if self.carInfo and self.carInfo.state == 1 and self.carAbssembleTime <= 0 then
            self.carAbssembleTime, self.carLang = self:getViewTiem(self.carInfo, self.ui.m_pNodeNpc1)
        end
    end

    if self.gateAssembleTime > 0 then
        self.gateAssembleTime = self.gateAssembleTime - 1

        if self.gateLang ~= "" then
            self.ui.m_pLabelName2:setString(getLang(self.gateLang, CC_SECTOA(self.gateAssembleTime)))
        else
            self.ui.m_pLabelName2:setString(CC_SECTOA(self.gateAssembleTime))
        end
        if self.cityInfo and self.cityInfo.state == 1 and self.gateAssembleTime <= 0 then
            self.gateAssembleTime, self.gateLang = self:getViewTiem(self.cityInfo, self.ui.m_pNodeNpc2)
        end
    end
    if self.carAbssembleTime <= 0 and self.gateAssembleTime <= 0 then
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
    end
end

function SBFRootAssembleIcon:closeButton()
    self.isViewbutton = false

    self.ui.m_pControlButton1:setEnabled(false)
    self.ui.m_pControlButton2:setEnabled(false)
    self.isAction = true

    local scale_back = self.isViewbutton and cc.ScaleTo:create(0.2, 1, 1) or cc.ScaleTo:create(0.2, 0, 1)

    local function callBack()
        self.ui.m_pControlButton1:setEnabled(self.isViewbutton)
        self.ui.m_pControlButton2:setEnabled(self.isViewbutton)
        self.isAction = false
    end
    local callFunc1 = cc.CallFunc:create(callBack)
    local seq = cc.Sequence:create(scale_back, callFunc1)
    self.ui.m_pNodeButton:runAction(seq)
end

function SBFRootAssembleIcon:gotoPointByPos(x, y)
    if WorldController:call("isInMap", x, y) then
        local instance = WorldMapView:call("instance")
        if instance then
            instance:call("removeCover")
            instance:call("gotoTilePoint", ccp(x, y), self.currentServerId)
        end
    end
end

function SBFRootAssembleIcon:gotoPoint(index)
    local pt = WorldController:call("getPointByIndex", index)

    if WorldController:call("isInMap", pt.x, pt.y) then
        local instance = WorldMapView:call("instance")
        if instance then
            instance:call("removeCover")
            instance:call("gotoTilePoint", pt, self.currentServerId)
        end
    end
end

--k5,k6
function SBFRootAssembleIcon:onControlButton1()
    if self.carInfo and self.carInfo.state == 1 then
        local pos = SBFMController.getInstance().car_root_pos[SkyBattlefieldController.myDirection]
        self:gotoPointByPos(pos.x, pos.y)
        self:closeButton()
    end

    --  self:gotoPoint(index)
end

function SBFRootAssembleIcon:onControlButton2()
    if self.cityInfo and self.cityInfo.state == 1 then
        local pos = SBFMController.getInstance().gate_root_pos[SkyBattlefieldController.myDirection]
        self:gotoPointByPos(pos.x, pos.y)
        self:closeButton()
    end
end

function SBFRootAssembleIcon:getMarchInfo(uuid, isNOCar)
    local ctl = SBFMController.getInstance()
    return isNOCar and ctl:getMarchInfo(uuid) or ctl:getRootMarchInfo(uuid)
end

function SBFRootAssembleIcon:touchEvent()
    if self.isAction then
        return
    end

    self.isViewbutton = not self.isViewbutton
    self.ui.m_pControlButton1:setEnabled(false)
    self.ui.m_pControlButton2:setEnabled(false)
    self.isAction = true
    local scale_back = self.isViewbutton and cc.ScaleTo:create(0.2, 1, 1) or cc.ScaleTo:create(0.2, 0, 1)

    local function callBack()
        self.ui.m_pControlButton1:setEnabled(self.isViewbutton)
        self.ui.m_pControlButton2:setEnabled(self.isViewbutton)
        self.isAction = false
    end
    local callFunc1 = cc.CallFunc:create(callBack)
    local seq = cc.Sequence:create(scale_back, callFunc1)
    self.ui.m_pNodeButton:runAction(seq)
end

return SBFRootAssembleIcon
