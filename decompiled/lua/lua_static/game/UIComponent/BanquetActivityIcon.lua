local BanquetActivityIcon = class("BanquetActivityIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function BanquetActivityIcon.create(nodeSize, contentSize)
    dump("BanquetActivityIcon.create-----------")
    if BanquetActivityIcon:isActivityOpen() == false then
        return false
    end
    local view = BanquetActivityIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then --设置view的尺寸属性
        return view
    end

    return false
end

function BanquetActivityIcon:initView(nodeSize, contentSize) --view初始化函数
    dump("BanquetActivityIcon.initView-----------")
    -- if not self:isOpen() then
    --     return false
    -- end
    self.ctl = require("game.FestivalActivities.FestivalActivitiesBanquetController"):getInstance()
    registerNodeEventHandler(self)

    CCLoadSprite:call("loadDynamicResourceByName", "face_banquet_activity")

    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("city_banquet_icon.png")
    bg:setPosition(nodeSize.width * 0.5, nodeSize.height * 0.5)
    bg:setScale(0.8)
    self:addChild(bg)

    local sprBg = CCLoadSprite:call("createSprite", "shengdianBoard_03.png")
    if sprBg then
        sprBg:setPosition(cc.p(nodeSize.width * 0.5, 8))
        self:addChild(sprBg)
    end

    self.label = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0, 0))
    if self.label then
        self.label:setColor(cc.c3b(255, 250, 230))
        self.label:setPosition(sprBg:getPosition())
        self:addChild(self.label)
    end

    self.EvtTimerCtl = XEvtTimer:bindNode(self)
    self.EvtTimerCtl:on(
        "FestivalActivitiesBanquetController.cmd.data",
        function()
            self:refreshView()
        end
    )
    self:checkVisible()
    self:doReqData()

    return true
end

function BanquetActivityIcon:onCleanup()
    self.EvtTimerCtl:off("FestivalActivitiesBanquetController.cmd.data")
    if self.timer1 then
        self.EvtTimerCtl:cancelTimer(self.timer1)
        self.timer1 = nil
    end
end

function BanquetActivityIcon:checkVisible()
    self:setVisible(false)
    if self:isActivityOpen() and sceneId ~= 11 then
        local banquetState = self.ctl:getBanquetState()
        local joinState = self.ctl:getJoinState()
        if banquetState == 1 and joinState == 1 then
            self:setVisible(true)
        end
    end
end

function BanquetActivityIcon:refreshView()
    self:checkVisible()
    if self:isVisible() then
        local timeoutAt = self.ctl:getTimeEndOfStateAt()
        if timeoutAt then
            if self.timer1 then
                self.EvtTimerCtl:cancelTimer(self.timer1)
                self.timer1 = nil
            end
            self.timer1 =
            self.EvtTimerCtl:createCounterTimer(
                timeoutAt,
                function(last)
                    if last < 0 then
                        if self.timer1 then
                            self.EvtTimerCtl:cancelTimer(self.timer1)
                            self.timer1 = nil
                        end
                        self.label:setString("")
                        self:doReqData()
                    else
                        self.label:setString(format_time(last))
                    end
                end
            )
        else
            self.label:setString("")
            self:doReqData()
        end
    end
end

function BanquetActivityIcon:updateEvent()
end

function BanquetActivityIcon:onSceneChanged(sceneId)
    self:checkVisible()
    if sceneId ~= 11 then
        self:doReqData()
    end
end

function BanquetActivityIcon:touchEvent()
    self.ctl:openActivityView()
end

-- function BanquetActivityIcon:isOpen()
--     if not self:isActivityOpen() then
--         return false
--     end
--     return true
-- end
function BanquetActivityIcon:doReqData()
    self.ctl:doReqData()
end

function BanquetActivityIcon:isActivityOpen()
    if isCrossServerNow() then
        return false
    end
    local FestivalActivitiesCtl =  require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    if not FestivalActivitiesCtl:isActivityOpenById("57434") then
        return false
    end
    return true
end

return BanquetActivityIcon
