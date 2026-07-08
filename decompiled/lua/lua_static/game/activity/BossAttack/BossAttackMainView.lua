--boss(伊欧德)来袭界面
local BossAttackMainView = class('BossAttackMainView', PopupBaseView)
local BossAttackCtl = require("game.activity.BossAttack.BossAttackCtl").getInstance()

function BossAttackMainView:create()
    local view = BossAttackMainView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "VampireBoss_face")
    Drequire("game.activity.BossAttack.BossAttackMainView_ui"):create(view, 1,nil)
    if view:initView() then
        return view
    end
end
function BossAttackMainView:ctor()
   
end
function BossAttackMainView:initView()
   
    for i=1,3 do
        tolua.cast(self.ui["m_clipBlood"..i], "cc.ClippingRectangleNode")
    end
    self:refreshUI()
    return true
end
function BossAttackMainView:refreshUI()
    local data = BossAttackCtl:getData()
    if table.isNilOrEmpty(data) then
        return
    end
    self.data = data
   
    local curBlood = tonumber(data.curHP)
    local maxBlood = tonumber(data.maxHP)

    local isDead = BossAttackCtl:isBossDead(data)
    
    local boss = BossAttackCtl:addBossSpine(data.bossId,self.ui.m_nodeBoss,true,isDead)
    if isDead then
        boss:setPosition(ccp(10,80))
    end
    --距离王座还有{}
    local curTileP = WorldController:call("getPointByIndex", tonumber(data.curPoint or 0))
    
    --local dis = BossAttackCtl:getDistance(data.curPoint,data.thronePoint)
    self.ui.m_lbDis:setString(getLang("52527231",curTileP.x,curTileP.y))
    --状态
    local stateTxt = isDead and "52527229" or "52527228"
    self.ui.m_lbState:setString(getLang(stateTxt))
    --血条
    self:refreshBloodBar(curBlood,maxBlood)
    --描述
    local descTxt = isDead and "52527239" or "52527232"
    self.ui.m_lbDesc:setString(getLang(descTxt))
    --未知事件时间
    self.ui.m_lbEventTime:setVisible( isDead)
    --奖励
    self.ui.m_nodeBox:setVisible( not isDead)
    self.ui.m_nodeMarch:setVisible(not isDead)
    if not isDead then
       
        local maxNum = tonumber(data.dailyMax)
        local curNum = math.max(maxNum - tonumber(data.remainCount),0)
        --剩余领奖次数
        local leftNum = tonumber(data.dailyRewardCount)
        local textFomat1 = "<s 18><c 808ba5ff>"
        local textFomat2 = "<c ecdcaaff>"
        --今日还可获得{0}次奖励
        local text = textFomat1..getLang("52527233",textFomat2..leftNum..textFomat1)
        local tempLb = cc.Label:createWithSystemFont(getLang("52527233",leftNum), "Helvetica", 18)
        local width = tempLb:getContentSize().width
        width = width > 500 and 500 or width +10
        local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
        self.ui.m_nodeBoxDesc:removeAllChildren()
        self.ui.m_nodeBoxDesc:addChild(contentLabel)
        self.ui.m_nodeBoxDesc:setPositionX(-width/2 -60)
        
        self.ui.m_lbBtnMarch:setString(curNum.."/"..maxNum)
        local sdayAttackResume = string.split(data.dayAttackResume,";")
        self.ui.m_lbMarch:setString(getLang("52527234",unpack(sdayAttackResume)))
        self.ui.m_marchBtn:setEnabled(curNum < maxNum)
    else
        self.ui.m_btnRank:setPositionX(0)
        utils.attachCDForLabel( self.ui.m_lbEventTime, tonumber(data.deadPeriodEndTime)/1000,nil,nil,nil,"52527240")
    end
    self:refreshProgressBox(data)
end
--进度宝箱
function BossAttackMainView:refreshProgressBox(data)
   
    local progressBarSize = self.ui.m_progressNode:getContentSize()
    local viewWidth = progressBarSize.width - 60
   
    local view =
        createACommonProgressView(
        data.awards,
        data.totalScore,
        function(one)
            BossAttackCtl:reqReward(one.target,one.index)
        end,
        viewWidth
    )
    if view then
        view:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
        self.ui.m_progressNode:removeAllChildren()
        self.ui.m_progressNode:addChild(view)
    end
end
--血条
function BossAttackMainView:refreshBloodBar(curBlood,maxBlood)
    
    local status,leftBloodCount,percent = self:getBloodStatusPercent(curBlood,maxBlood)
    for i=1,3 do
        self.ui["m_clipBlood"..i]:setVisible( i >= status)
    end
    local rect = self.ui["m_clipBlood"..status]:getClippingRegion()
    rect.width = 420 * percent
    self.ui["m_clipBlood"..status]:setClippingRegion(rect)  
    self.ui.m_lbBloodNum:setString("x"..leftBloodCount)
    local perStr = string.format("%.2f", curBlood/maxBlood*100)
    self.ui.m_lbBlood:setString(perStr.."%")
    self.ui.m_lbBloodNum:setVisible(curBlood > 0)
end
--获得血量阶段分为三个阶段
function BossAttackMainView:getBloodStatusPercent(curBlood,maxBlood)
    local ave = maxBlood/3
    local status = 3
    local use = maxBlood - curBlood
    for i=1,3 do
        if use < ave * i  then
            status = i
            break
        end 
    end
    local leftBloodCount = 3-status+1
    local percent = (ave*status-use)/ave
    return status,leftBloodCount,percent
end
function BossAttackMainView:onClickRankBtn()
    -- --开始游戏
    local view = Drequire("game.activity.BossAttack.BossAttackRankView"):create()
    PopupViewController:addPopupInView(view)
end
function BossAttackMainView:onClickMarchBtn()
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")  
    for k, v in pairs(marchInfo) do       
        if v:getProperty("ownerType") == PlayerType.PlayerSelf  and  v:getProperty("marchType") == MarchMethodType.METHOD_BOSS_ATTACK then                 
            CCCommonUtilsForLua:call('flyHint', '', '', getLang('670706'))
            return
        end        
    end
    WorldController:call("openMarchDeploy", tonumber(self.data.curPoint), 1, 0, MarchMethodType.METHOD_BOSS_ATTACK)
end
function BossAttackMainView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("9461739"))
    PopupViewController:addPopupView(view)
end
function BossAttackMainView:onClickBoxBtn()
    local rewardId =  self.data.attackRewardId
    local  reward = arrayToLuaTable(GlobalData:call("getCachedRewardData", rewardId))
    if  table.isNilOrEmpty(reward) then
        GlobalData:call("shared"):call("requestRewardData", rewardId)
    end
    local view = Drequire("commonView.RewardListShowView"):create({
        rewardId = rewardId, 
        reward= reward,
    })
    PopupViewController:call("addPopupView", view)
end
function BossAttackMainView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52527242"),{title = getLang("52527241")})
    PopupViewController:addPopupView(view)
end
function BossAttackMainView:closeUI()
    PopupViewController:call("removePopupView", self)
end
function BossAttackMainView:onEnter() 
    self.ui.m_titleTxt:setString(getLang("52527221"))
    --BossAttackCtl:reqData()
end

function BossAttackMainView:onExit()
  
end
return BossAttackMainView
