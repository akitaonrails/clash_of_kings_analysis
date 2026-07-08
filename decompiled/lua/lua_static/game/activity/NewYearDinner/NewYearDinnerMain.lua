-- 年夜饭主界面
-- local NewYearDinnerMain = class('NewYearDinnerMain', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local NewYearDinnerController = require('game.activity.NewYearDinner.NewYearDinnerController')
local NewYearDinnerCell = class("NewYearDinnerCell", CCTableViewCell)
local NewYearDinnerRankCell = Drequire('game.activity.NewYearDinner.NewYearDinnerRankCell')

local NewYearDinnerMain = class("NewYearDinnerMain", function() 
    return cc.Layer:create() 
end)

function NewYearDinnerMain:create(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "NewYearDinner_face")
    
    local view = NewYearDinnerMain.new()
    Drequire("game.activity.NewYearDinner.NewYearDinnerMain_ui"):create(view, 0, viewSize)
    if view:initView() then
        return view
    end
end

function NewYearDinnerMain:updateStamp()
	local _stamp =  LuaController:call("getWorldTime")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then

        local isRward = self.control:isRewardTime()
        local str = isRward and "52666044" or "671104"
        self.ui.m_labelStamp:setString(getLang(str)..format_time(_time))

        if isRward then
            self.ui.m_lblGet:setString(getLang("45000723"))
            self.ui.m_btnGet:setEnabled(false)
        end 
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end


function NewYearDinnerMain:OnTimeUpdate()
    -- 剩余时间
    local act = ActivityController:call("getActObj", tostring(self.control:getActId()))
    if not act then
        return
    end 
    self.v_endTime  = act:getProperty("endTime")

    self.v_endTime  = self.control:isRewardTime() and self.v_endTime or self.control:getRewardTime()

    if self.v_endTime >  LuaController:call("getWorldTime") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end

end 

function NewYearDinnerMain:initView()
    self.control = NewYearDinnerController:getInstance()
    self.m_dinnerList = {}
    self.m_rankList = {}
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})
    self.m_tableViewRank = Utils.createTableView({parent = self.ui.m_nodeRankList, owner = self})
    --52512545=年夜饭
    -- self.ui.m_titleTxt:setString(getLang('52512545'))
    --52512549=当前菜品
    local curDinnerDesc = self.control:isDinnerNewYear() and getLang('52512549') or getLang('80000469')
    self.ui.m_lblCurDinner:setString(curDinnerDesc)
    -- 52512553=名次
    -- 52512554=领主
    -- 52512555=昵称
    -- 52512556=等级
    -- 52512557=菜品积分
    --52512573=贡献菜谱
    --52512574=吃年夜饭
    local rank5Desc = self.control:isDinnerNewYear() and getLang('52512557') or getLang('80000468')
    local donateDesc = self.control:isDinnerNewYear() and getLang('52512573') or getLang('80000478')
    local eatDesc = self.control:isDinnerNewYear() and getLang('52512574') or getLang('80000493')
    
    self.ui.m_lblRank1:setString(getLang('52512553'))
    self.ui.m_lblRank2:setString(getLang('52512554'))
    self.ui.m_lblRank3:setString(getLang('52512555'))
    self.ui.m_lblRank4:setString(getLang('52512556'))
    self.ui.m_lblRank5:setString(rank5Desc)
    self.ui.m_lblDonate:setString(donateDesc)
    self.ui.m_lblEat:setString(eatDesc)
    self.ui.m_labelStamp:setColor(cc.c3b(236,220,170))

   -- self:OnTimeUpdate()
    return true
end

function NewYearDinnerMain:updateView()
    -- 头部
    local allianceName = self.control:getDataByKey('allianceName')
    self.ui.m_lblAlliance:setString(getLang('52512546', allianceName)) --52512546=联盟：{0}
    local score = self.control:getDataByKey('score')
    local scoreDescId = self.control:isDinnerNewYear() and "52512547" or "80000490"
    self.ui.m_lblScore:setString(getLang(scoreDescId, score))--52512547=菜品积分：{0}
    local currScoreQualityCfg = self.control:getCurrentScoreQualityConfig()
    local levelName = '-'
    local quality = 0
    if currScoreQualityCfg then
        levelName = getLang(currScoreQualityCfg.name)
        quality = currScoreQualityCfg.quality
    end
    self.ui.m_lblLevel:setString(getLang('52512548', levelName))--52512548=等级：{0}
    local dishColor = self.control:getDishColorByQuality(quality)
    self.ui.m_lblLevel:setColor(dishColor)
    self.m_dinnerList = self.control:getAllianceDishes()
    Utils.reloadData(self.m_tableView)
    -- 52512550=放置
    -- 52512551=前往
    self.timeDialogId = self.control:isDinnerNewYear() and "52512552" or "80000476"
    self.timeEatDesc = self.control:isDinnerNewYear() and getLang('52512565') or getLang('80000477')
    local pointId = self.control:getDataByKey('pointId')
    self.m_haveBuild = not string.isNilOrEmpty(pointId) --是否放置建筑
    local dialog = '52512550'
    if self.m_haveBuild then
        dialog = '52512551'
    end
    self.ui.m_lblGet:setString(getLang(dialog))
    --倒计时
    self:initEndTime()
    --低版本
    if self.control:isRewardTime() then
        self.ui.m_lblGet:setString(getLang("45000723"))
        self.ui.m_btnGet:setEnabled(false)
    end 

    local isLowVersion = self.control:isLowVersion()
    self.ui.m_lowVersion:setVisible(isLowVersion)
    if isLowVersion then
        local stateStartTime = tonumber(self.control:getDataByKey('start2') or 0)/1000
        local now = getTimeStamp()
        local leftTime = stateStartTime - now
        CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprEatIcon, leftTime>0)
        self.ui.m_btnEat:setEnabled(leftTime<=0)
    end
    -- 中间
    self.m_rankList = self.control:getDataByKey('ranks') or {}
    Utils.reloadData(self.m_tableViewRank)

    --底部
    self:createScoreRewardView()
end

function NewYearDinnerMain:initEndTime()
    -- 倒计时
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    self.m_entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function NewYearDinnerMain:updateTime()
    -- 刷新时间
    local stateStartTime = tonumber(self.control:getDataByKey('start2') or 0)/1000
    local now = getTimeStamp()
    local stateEndTime = tonumber(self.control:getDataByKey('end2') or 0)/1000
    local leftTime = stateStartTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        self.ui.m_lblTime:setString(getLang(self.timeDialogId, CC_SECTOA(leftTime)))  --52512552={0}后开饭

     
    else
        -- 结束
        self.ui.m_lblTime:setString(self.timeEatDesc)--52512565=已开饭
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
    end
end

function NewYearDinnerMain:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if tab == self.m_tableView then
        if not cell then
            cell = NewYearDinnerCell:create()
        end
        cell:refreshCell(self.m_dinnerList[idx+1], idx)
    else
        if not cell then
            cell = NewYearDinnerRankCell:create()
        end
        cell:refreshCell(self.m_rankList[idx+1], idx)
    end
    return cell
end

function NewYearDinnerMain:numberOfCellsInTableView(tab)
    if tab == self.m_tableView then
        return #self.m_dinnerList
    end
    return #self.m_rankList
end

function NewYearDinnerMain:cellSizeForTable(tab, idx)
    if tab == self.m_tableView then
        return 58, 56
    end
    return 640, 87
end

function NewYearDinnerMain:tableCellTouched(tab, cell)
    if cell and cell.touchCell then
        cell:touchCell()
    end
end

-- 创建进度奖励显示
function NewYearDinnerMain:createScoreRewardView()
	local _precessData = self.control:getProgressData()
    if _precessData and #(_precessData) > 0 then
        local listWidth = 640
        local interval = listWidth * 0.9 / #(_precessData)
        interval = interval > 100 and interval or 100
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, listWidth, interval)
        if _view then
            _view:setScale(0.8)
            self.ui.m_rewardNode:removeAllChildren()
            self.ui.m_rewardNode:addChild(_view)
        end
    end
    --52512659=我的积分：{0}
    self.ui.m_myScore:setString(getLang("133007"))
    self.ui.m_myScore2:setString(CC_CMDITOA(self.control:getDataByKey('process')))
    local len1 = self.ui.m_myScore:getContentSize().width
    local len2 = self.ui.m_myScore2:getContentSize().width
    self.ui.m_myScore:setPositionX(320+len1/2-len2/2)
    self.ui.m_myScore2:setPositionX(320+len1/2-len2/2+5)
end

function NewYearDinnerMain:checkGuide()
    self.ui.m_nodeTip:stopAllActions()
    local canGuide = self.control:checkGuide()
    self.ui.m_nodeTip:setVisible(canGuide)
    if canGuide then
        self.control:saveGuideNum()
        local startX = 530
        local startY = -410
        local moveTo1 = cc.MoveTo:create(0.5, ccp(startX-16, startY-10))
        local moveTo2 = cc.MoveTo:create(0.5, ccp(startX, startY))
        local rpt = cc.Repeat:create(cc.Sequence:create(moveTo1, moveTo2), 3)
        local act = cc.Spawn:create(rpt, cc.Sequence:create(cc.DelayTime:create(3), cc.CallFunc:create(function ()
            self.ui.m_nodeTip:setVisible(false)
        end)))
        self.ui.m_nodeTip:setPosition(cc.p(startX, startY))
        self.ui.m_nodeTip:runAction(act)
    end
end

function NewYearDinnerMain:onClickFAQ()
	local tbl = {}
    local content = getLang("52512564") 
    if not self.control:isDinnerNewYear() then
        content = GlobalDataCtr.checkIsGreenServer() and getLang("52027174") or getLang("80000492")
    end
    tbl.info = content
    tbl.title = getLang("108730")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(tbl)
    PopupViewController:addPopupView(view)

    -- tbl["content"] =  content
    -- tbl["title"] = getLang("108730")
    -- local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    -- PopupViewController:addPopupView(view)
end

-- 前往/放置
function NewYearDinnerMain:onClickGet()
    local isLowVersion = self.control:isLowVersion()
    if isLowVersion then
        --145035=你的版本过低，升级到最新版本可以体验此功能
        LuaController:flyHint("", "", getLang("145035"))
        return
    end
    local isPut = not self.m_haveBuild
    local index = WorldController:call("getIndexByPoint", WorldController:call("getInstance"):getProperty("selfPoint"))
    if isPut then
        --联盟堡垒位置
        index = self.control:getDataByKey('ttPointId')
        if string.isNilOrEmpty(index) then
            --52512603=无法放置，请先建造联盟堡垒！
            LuaController:flyHint("", "", getLang("52512603"))
            return
        end
        index = tonumber(index)
        -- 放置 传一堆参数
        WorldController:call("getInstance"):setProperty("buildAllianceTerritory", 1)
        WorldController:call("getInstance"):setProperty("allianceTerritoryIndex", index)
        WorldController:call("getInstance"):setProperty("openTargetIndex", index)
        WorldController:call("getInstance"):setProperty("allianceTerritoryType", WorldCityType.TERRITORY_DINNER_TABLE)
        WorldController:call("getInstance"):setProperty("allianceTerritoryId", 0)
    else
        index = self.control:getDataByKey('pointId')
    end
    local point = WorldController:call("getPointByIndex", tonumber(index))
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
		WorldMapView:call("instance"):call("gotoTilePoint", point)
	else
		SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, tonumber(index))
	end
    PopupViewController:call("forceClearAll", true)
end
-- 点击奖励
function NewYearDinnerMain:onClickReward()
    local view = Drequire('game.activity.NewYearDinner.NewYearDinnerReward'):create()
    PopupViewController:addPopupView(view)
end

-- 点击捐献
function NewYearDinnerMain:onClickDonate()
    local view = Drequire('game.activity.NewYearDinner.NewYearDinnerDonate'):create(self.cityIndex)
    PopupViewController:addPopupInView(view)
end

--点击吃年夜饭
function NewYearDinnerMain:onClickEat()
    self.control:reqEatDinner()
end

function NewYearDinnerMain:onEatDinner()
    --todo
end

function NewYearDinnerMain:onEnter()
    gNotifierCenter:listen(Events.NewYearDinnerOnReceiveBox, self.createScoreRewardView, self)
    gNotifierCenter:listen(Events.NewYearDinnerOnData, self.updateView, self)
    gNotifierCenter:listen(Events.NewYearDinnerOnEatDinner, self.onEatDinner, self)
    self.control:reqData()
  
    self:checkGuide()

    self:OnTimeUpdate()
end

function NewYearDinnerMain:onExit()
    gNotifierCenter:ignoreScope(self)
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end

    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

-----------------NewYearDinnerCell-------------
function NewYearDinnerCell:create()
    local cell = NewYearDinnerCell.new()
    CCBLoadFile("NewYearDinnerCell", cell)
    cell:initCell()
    return cell
end

function NewYearDinnerCell:initCell()
    
end

function NewYearDinnerCell:refreshCell(info, idx)
    self.m_info = info
    local data = info.data
    local itemId = data.disheId
    -- local icon = CCCommonUtilsForLua:call("getIcon", tostring(itemId))
    -- self.m_sprItem:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
    -- CCCommonUtilsForLua:setSpriteMaxSize(self.m_sprItem, 66, false)
    -- CCCommonUtilsForLua:call("setSpriteGray", self.m_sprItem, not info.active)
	LibaoCommonFunc.createItemInfoShow({type=0,itemId=itemId}, self.m_nodeItem, 50, nil, nil, nil, true)
    local sprIcon = self.m_nodeItem:getChildByTag(GOODS_ICON_TAG)
    local sprBg = self.m_nodeItem:getChildByTag(GOODS_BG_TAG)
    if sprIcon then
        CCCommonUtilsForLua:call("setSpriteGray", sprIcon, not info.active)
    end
    if sprBg then
        CCCommonUtilsForLua:call("setSpriteGray", sprBg, not info.active)
    end
end

return NewYearDinnerMain