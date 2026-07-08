-- @Author:fenghaibin 
-- @Date: 2022-01-04
-- @Description: 策划的福利 主页面

local PlanningWelfareView = class("PlanningWelfareView", function() 
    return cc.Layer:create() 
end)

function PlanningWelfareView:ctor(viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"PlanningWelfareView.ccbi",0,viewSize,true,
    {'onClickBtnFaq','onBtnGet1','onBtnGet2','onBtnGet3'})
	self:initView() 
end

function PlanningWelfareView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.PlanningWelfare.PlanningWelfareMgr").getInstance()
    end
    return self.m_mgrIns
end

function PlanningWelfareView:initView()
    self:initStaticTxt()
    self:initAnimAndParNode()
    self:getMgrIns():getEvent('refreshView'):add(self.refreshView,self)
    self:updateTimer()
    self:getMgrIns():reqData()
end

function PlanningWelfareView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_rwdDes1,getLang('52247062') },
        {self.ui.m_rwdDes2,getLang('52247063') },
        {self.ui.m_rwdDes3,getLang('52247064') },
	}
    local curLanguage = LocalController:call("getLanguageFileName")
    if curLanguage ~= "zh_TW" and curLanguage ~= "zh_CN" then
        staticTextArr = {
            {self.ui.m_rwdDesMarquee1,getLang('52247062') },
            {self.ui.m_rwdDesMarquee2,getLang('52247063') },
            {self.ui.m_rwdDesMarquee3,getLang('52247064') },
        }
    end
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
end

--特殊特效动画在这里添加
function PlanningWelfareView:initAnimAndParNode( )
    for i = 1, 2 do
        local resName = string.format("QueueGlow_%d", i)
        local particle1 = ParticleController:call("createParticle", resName)
        if particle1 then
            self.ui.m_parNode1:addChild(particle1)
            self.ui.m_parNode1:setVisible(false)
        end
        local particle2 = ParticleController:call("createParticle", resName)
        if particle2 then
            self.ui.m_parNode2:addChild(particle2)
            self.ui.m_parNode2:setVisible(false)
        end
        local particle3 = ParticleController:call("createParticle", resName)
        if particle3 then
            self.ui.m_parNode3:addChild(particle3)
            self.ui.m_parNode3:setVisible(false)
        end
    end
end

function PlanningWelfareView:refreshView(data)
    local dataTbl = self:getMgrIns():getCurDataMem('datas')
    local curTime = getTimeStamp()
    local sprTbl = {
        {'xinnianbainian_xiaonian.png', 'xinnianbainian_xiaonian2.png'},
        {'xinnianbainian_xinnian.png', 'xinnianbainian_xinnian2.png'},
        {'xinnianbainian_yuanxiao.png', 'xinnianbainian_yuanxiao2.png'},
    }
    for idx = 1, 3 do
        local nodeName = 'm_timeNode' .. idx
        local parNode = 'm_parNode' .. idx
        local sprNode = 'm_spr' .. idx
        local groupData = dataTbl[idx]
        local receiveTime = atoi(groupData.receiveTime)/1000
        local lastTime = receiveTime - curTime
        if lastTime <= 0 then
            local canGet = self:getMgrIns():isCanGetReward(groupData.groupId)
            self.ui[nodeName]:setVisible(false)
            self.ui[parNode]:setVisible(canGet)
            local sprName = canGet and sprTbl[idx][1] or sprTbl[idx][2]
            local picFrame = utils.getSafeSpriteFrame( sprName, "blankFrame.png" )
            if picFrame then
                self.ui[sprNode]:setSpriteFrame(picFrame)
            end
        end
    end
end

function PlanningWelfareView:onCleanup()
    self:getMgrIns():getEvent('refreshView'):remove(self.refreshView,self)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function PlanningWelfareView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52246942")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function PlanningWelfareView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
            local dataTbl = self:getMgrIns():getCurDataMem('datas')
            if not table.isNilOrEmpty(dataTbl) then
                local curTime = getTimeStamp()
                for idx = 1, 3 do
                    local txtName = 'm_timeActTxt' .. idx
                    local groupData = dataTbl[idx]
                    local receiveTime = atoi(groupData.receiveTime)/1000
                    local lastTime = receiveTime - curTime
                    if lastTime > 0 then
                        self.ui[txtName]:setString(getLang('52247072',format_time(lastTime)))
                    elseif lastTime == 0 then
                        self:refreshView()
                        self:getMgrIns():pushUpdateTipCountMsg()
                    end
                end
            end
        end
    end)
end

function PlanningWelfareView:onBtnGet1(pSender, event)
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end
    self:showOrReqData(1)
end

function PlanningWelfareView:onBtnGet2(pSender, event)
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end
    self:showOrReqData(2)
end

function PlanningWelfareView:onBtnGet3(pSender, event)
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end
    self:showOrReqData(3)
end

function PlanningWelfareView:showOrReqData(idx)
    local dataTbl = self:getMgrIns():getCurDataMem('datas')
    local groupId = dataTbl[idx].groupId
    if self:getMgrIns():isCanGetReward(groupId) then
        self:getMgrIns():reqGetReward(groupId)
    else
        local rewardId = dataTbl[idx].rewardId
        local rwd_data = self:getMgrIns():getRewards(rewardId)
        local view = Drequire("commonView.RewardListShowView"):create({reward = rwd_data.data})
        view:setRateBtnStatus(false)
        PopupViewController:addPopupView(view)
        if self:getMgrIns():checkHadGetRewardByIndex(idx) then
            LuaController:flyHint("", "", getLang("9700329"))
        end
    end
end

function PlanningWelfareView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52247073")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return PlanningWelfareView