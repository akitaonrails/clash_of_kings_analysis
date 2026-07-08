local CivilizationTimeLimitedActiveLayer =
    class(
    "CivilizationTimeLimitedActiveLayer",
    function()
        return cc.Layer:create()
    end
)

local CivilizationTimeLimitedCtl =
    require("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedController").getInstance()

function CivilizationTimeLimitedActiveLayer.create()
    local view = CivilizationTimeLimitedActiveLayer.new()
    Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedActiveLayer_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function CivilizationTimeLimitedActiveLayer:initView()
    Dprint("CivilizationTimeLimitedActiveLayer:initView")
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local info_pic = playerInfo:getProperty("pic")
    local info_picVer = playerInfo:getProperty("picVer")
    local info_uid = playerInfo:getProperty("uid")
    local info_picfraId = playerInfo:getProperty("picfraId")
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)
    local userName = playerInfo:getProperty("name")
    if GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        local allianceInfo = playerInfo:getProperty("allianceInfo")
        local allianceShortName = allianceInfo and allianceInfo:getProperty("shortName")
        userName = "(" .. allianceShortName .. ") " .. userName
    end
    self.ui.m_pLabelTTF116:setString(getLang("182118", CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "fortress_event_setting", "k2")))
    local buffCfg = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "fortress_event_setting", "k1")
    if buffCfg and buffCfg ~= "" then 
        local buffList = string.split(buffCfg,";")
        for i = 1, #buffList do
            local itemData = { type = 0, itemId = buffList[i]}
            local picNode = self.ui["m_buffNode"..i]
            LibaoCommonFunc.createItemInfoShow(itemData, picNode, 46, nil, nil, nil, true)
        end
    end
    self.ui.m_nodeHead:removeAllChildren()
    self.ui.m_nodeHead:addChild(headIcon)
    self.ui.m_rankGlobal:setString(userName)

    if playerInfo:call("isUseCustomPic") then
        local headImgNode = HFHeadImgNode:call("create")
        headImgNode:call(
            "initHeadImgUrl2",
            self.ui.m_nodeHead,
            playerInfo:call("getCustomPicUrl"),
            1,
            100,
            true,
            cc.p(0, 0)
        )
    end

    local _touchLayer = cc.Layer:create()
    self:addChild(_touchLayer)
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
            self:onTouchEnded(x, y)
        end
    end
    _touchLayer:registerScriptTouchHandler(touchHandle)
    _touchLayer:setTouchEnabled(true)
    _touchLayer:setSwallowsTouches(false)

    self:updateUI()
    return true
end

-- 更新UI
function CivilizationTimeLimitedActiveLayer:updateUI()
    self.ui.m_labelCurOver:setVisible(false)
    self.ui.m_labelTotalOver:setVisible(false)
    local _data = CivilizationTimeLimitedCtl:getInfo()
    if _data then
        self:updateTime()

        -- 本期总战力值
        local _totalScore = CivilizationTimeLimitedCtl:getFormatNum(_data.allScore.process_num)
        self.ui.m_valuePower:setPositionX(self.ui.m_labelPower:getPositionX() + self.ui.m_labelPower:getContentSize().width + 15)
        self.ui.m_valuePower:setString(_totalScore)
        -- 本日总战力值
        local _singleScore = CivilizationTimeLimitedCtl:getFormatNum(_data.singleScore.process_num)
        self.ui.m_valuePowerDaily:setPositionX(self.ui.m_labelPowerDaily:getPositionX() + self.ui.m_labelPowerDaily:getContentSize().width + 15)
        self.ui.m_valuePowerDaily:setString(_singleScore)

        self.ui.m_scoreCur:setString(getLang("182119"))
        self.ui.m_scoreTotal:setString(getLang("182120"))
        
        -- 驻守士兵
        self.ui.m_powerStation:setString(CivilizationTimeLimitedCtl:getFormatNum(_data.scoreType1))
        -- 收集资源
        self.ui.m_powerCollection:setString(CivilizationTimeLimitedCtl:getFormatNum(_data.scoreType2))
        -- 掠夺资源
        self.ui.m_powerRob:setString(CivilizationTimeLimitedCtl:getFormatNum(_data.scoreType3))
        -- 消灭士兵
        self.ui.m_powerKill:setString(CivilizationTimeLimitedCtl:getFormatNum(tonumber(_data.scoreType4) + tonumber(_data.scoreType5)))

        if _data.isOver == "1" then --进行中
            self.ui.m_remainTimeBg:setVisible(true)
            -- 当前奖励列表
            self.ui.m_nodeRewardCur:removeAllChildren()
            local _singleReward = CivilizationTimeLimitedCtl:getBoxData(_data.singleScore)
            if _singleReward and #_singleReward > 0 then
                local _view = Drequire("game.CommonPopup.CommonProgressView").create(_singleReward, 600)
                if _view then
                    self.ui.m_nodeRewardCur:addChild(_view)
                end
            end

            -- 全部奖励列表
            local _allReward = CivilizationTimeLimitedCtl:getBoxData(_data.allScore)
            self.ui.m_nodeRewardTotal:removeAllChildren()
            if _allReward and #_allReward > 0 then
                local _view = Drequire("game.CommonPopup.CommonProgressView").create(_allReward, 600)
                if _view then
                    self.ui.m_nodeRewardTotal:addChild(_view)
                end
            end

            -- 粒子	achieveType|int 积分类型  0,全兵种;1,步兵；2，骑兵；3，弓兵；4，车兵
            -- local _nodeEffect = self.ui["m_nodeEffect" .. _data.singleScore.dayNum]
            -- if _nodeEffect then
            --     _nodeEffect:removeAllChildren()
            --     local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
            --     local plistPath = rootPath .. "skinparticle/"
            --     local tblParticle = {
            --         {"mofashu_mianfei1", 0, 23, 0.6, 1}, --上
            --         {"mofashu_mianfei1", 0, -23, 0.6, 1}, --下
            --         {"mofashu_mianfei2", -60, 0, 1, 0.6}, --左
            --         {"mofashu_mianfei2", 60, 0, 1, 0.6} --右
            --     }
            --     for _, parInfo in pairs(tblParticle) do
            --         if parInfo and #parInfo >= 3 then
            --             local particle = ParticleController:call("createParticleForLua", plistPath .. parInfo[1])
            --             if particle then
            --                 _nodeEffect:addChild(particle)
            --                 particle:setContentSize(99999, 99999)
            --                 particle:setPosition(parInfo[2], parInfo[3])
            --                 particle:setScaleX(parInfo[4])
            --                 particle:setScaleY(parInfo[5])
            --             end
            --         end
            --     end
            -- end
        else
            self.ui.m_remainTimeBg:setVisible(false)
            self.ui.m_labelCurOver:setVisible(true)
            self.ui.m_labelTotalOver:setVisible(true)
        end
    end
end

function CivilizationTimeLimitedActiveLayer:updateTime()
    local _data = CivilizationTimeLimitedCtl:getInfo()
    if _data == nil or _data.isOver == "0" then
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        return
    end
    if _data then
        local _stamp = GlobalData:call("getTimeStamp")
        -- 剩余时间
        local _endTime = tonumber(_data.allScore.endTime) or 0
        local _time = _endTime / 1000 - _stamp
        if _time >= 0 then
            local _totoalTime = format_time(_time)
            self.ui.m_labelRemainTime:setString(getLang("182078", _totoalTime)) --182078=剩余时间:{0}
            self.ui.m_remainTimeTotal:setString(getLang("182084", _totoalTime)) --182084=剩余领奖时间：{0}
        else
            if self.v_scheduleId then
                self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            end
        end

        _endTime = tonumber(_data.singleScore.endTime) or 0
        _time = _endTime / 1000 - _stamp
        if _time >= 0 then
            local _curTime = format_time(_time)
            self.ui.m_remainTimeCur:setString(getLang("182084", _curTime)) --182084=剩余领奖时间：{0}
        end
    end
end

local FUN_BUILD_BARRACK1 = 423000 --兵营
local FUN_BUILD_BARRACK2 = 424000 --马厩
local FUN_BUILD_BARRACK3 = 425000 --靶场
local FUN_BUILD_BARRACK4 = 426000 --战车
-- 点击信息
function CivilizationTimeLimitedActiveLayer:onClickBtnInfo()
    local view = Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedInfoView").create()
    PopupViewController:addPopupView(view)
end

-- 点击日历
function CivilizationTimeLimitedActiveLayer:onClickBtnCalendar()
    local view = Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedDesView").create()
    PopupViewController:addPopupView(view)
end

-- 点击驻防
function CivilizationTimeLimitedActiveLayer:onClickTrainingInfantry()
    Dprint("CivilizationTimeLimitedActiveLayer:onClickTrainingInfantry")
    local index = CivFortressController:getCivFortressIndex()
    if index then WorldController:call("getInstance"):setProperty("openTargetIndex", index) end
    CivFortressController:fireCommonEvent("placeOrViewCivFortrss")
end

-- 点击采集
function CivilizationTimeLimitedActiveLayer:onControlTrainingCavalry()
    Dprint("CivilizationTimeLimitedActiveLayer:onControlTrainingCavalry")
    CivFortress2Controller:fireCommonEvent("openMainView")
end

-- 点击掠夺
function CivilizationTimeLimitedActiveLayer:onControlTrainingBowmen()
    Dprint("CivilizationTimeLimitedActiveLayer:onControlTrainingBowmen")
    CivFortressController:fireCommonEvent("placeOrViewCivFortrss")
end

-- 点击消灭
function CivilizationTimeLimitedActiveLayer:onControlTrainingVehicle()
    Dprint("CivilizationTimeLimitedActiveLayer:onControlTrainingVehicle")
    CivFortressController:fireCommonEvent("placeOrViewCivFortrss")
end

function CivilizationTimeLimitedActiveLayer:onClickBtnDes1()
    local view = Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedDetailView").create("0")
    PopupViewController:addPopupView(view)
end

function CivilizationTimeLimitedActiveLayer:onClickBtnDes2()
    local view = Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedDetailView").create("1")
    PopupViewController:addPopupView(view)
end

function CivilizationTimeLimitedActiveLayer:onClickBtnDes3()
    local view = Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedDetailView").create("1")
    PopupViewController:addPopupView(view)
end

function CivilizationTimeLimitedActiveLayer:onClickBtnDes4()
    local view = Drequire("game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedDetailView").create("2")
    PopupViewController:addPopupView(view)
end

-- 跳转到指定建筑
function CivilizationTimeLimitedActiveLayer:jumpToTarget(targetId)
    Dprint("CivilizationTimeLimitedActiveLayer:jumpToTarget", targetId)
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId == SCENE_ID_MAIN then
        CCCommonUtilsForLua.jumpToTarget(1, targetId)
    else
        SceneController:call("gotoScene", SCENE_ID_MAIN)
    end
    PopupViewController:call("removeAllPopupView")
end

function CivilizationTimeLimitedActiveLayer:onEnter()
    registerScriptObserver(self, self.updateUI, "CivilizationTimeLimitedActiveLayer:updateUI")
    self.v_scheduleId =
        self:getScheduler():scheduleScriptFunc(
        function(dt)
            self:updateTime()
        end,
        1,
        false
    )
end

function CivilizationTimeLimitedActiveLayer:onExit()
    unregisterScriptObserver(self, "CivilizationTimeLimitedActiveLayer:updateUI")
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function CivilizationTimeLimitedActiveLayer:onTouchBegan(x, y)
    return true
end

function CivilizationTimeLimitedActiveLayer:onTouchEnded(x, y)
end

return CivilizationTimeLimitedActiveLayer
