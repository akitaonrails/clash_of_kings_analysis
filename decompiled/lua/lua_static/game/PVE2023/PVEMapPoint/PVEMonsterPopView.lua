--pve探索出怪
local  PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMonsterPopView = class("PVEMonsterPopView",
    function ( )
        return PopupBaseView:create()
    end)

PVEMonsterPopView.__index = PVEMonsterPopView

local TEAM_STATE = {
    NOT_CREATE = 1,
    IS_LEADER = 2,
    IS_MEMBER = 3,
    NOT_MEMBER_FULL = 4,
    CAN_ADD = 5,
}
local PUSH_TYPE = {
    TEAM_CREATE = 1,--推送创建队伍
    TEAM_ADD = 2,--加入队伍
    TEAM_LEAVE = 3,--离开队伍
    TEAM_KICK = 4,--踢人
    TEAM_DELETE = 5,--队伍解散
}
function PVEMonsterPopView:create(params)
    local view = PVEMonsterPopView.new()
    local isGroup = view:initConfig(params)
    local ccbi = isGroup and "PVEMonsterGroupPopView.ccbi" or "PVEMonsterPopView.ccbi"
    utils.getExtendClass( "Template_ui" ):create(view,ccbi,0,nil,true,{"onClickBtn","onClickBtnDismiss"})
    if view:initView(params) then
        return view
    end
end
function PVEMonsterPopView:initConfig(params)
    self.suggestPower = 0
    self.cityIndex = params.index
    self.PVEConfig = PVEMapCtl:getPVEConfig()
    local instance = PVEMapController:call("getInstance")
    local cityInfo = instance:call("getCityInfoByIndex", self.cityIndex)
    local luaMap = cityInfo:call("getLuaMap")
    self.monsterHp = luaMap.monsterHp
	self.monsterId  = luaMap.pointItem or luaMap.monsterId
    if string.isNilOrEmpty(self.monsterId) then
        return false
    end
    local monsterConfig = self.PVEConfig:getMonsterConfig(self.monsterId)
    self.maxUsers = monsterConfig and atoi(monsterConfig.max_user) or 0
    return  self.maxUsers > 1
end
function PVEMonsterPopView:initView(params)
    self.yesNoViewNum = 0
    local cityIndex = params.index
    registerTouchHandler(self)
    tolua.cast(self.ui.m_clipGreen, "cc.ClippingRectangleNode")
    tolua.cast(self.ui.m_clipTime, "cc.ClippingRectangleNode")
    self.ui.m_lb2:setString(getLang("164838"))
    
    self.ui.m_lbHP:setString("HP")
    --坐标
    local instance =  PVEMapController:call("getInstance")
	local pt = instance:call("getTilePtByIndex",  tonumber(cityIndex))
    local ptStr = table.concat({"X:",pt.x,",","Y:",pt.y})
    self.ui.m_lbPt:setString(ptStr)
    --消耗的体力
    if self.ui.m_lbTili then
        self.ui.m_lbTili:setString("x1")
    end
  
    self.stateUI = -1
    if self.ui.m_listTableView then
        TableViewSmoker:createView(self.ui, "m_listTableView", "game.PVE2023.PVETeamCell", 0, 10, "PVETeamCell")
    end
    return true
end
function PVEMonsterPopView:setMonsterUI()
    if string.isNilOrEmpty(self.monsterId) then
        self:closeSelf()
        return
    end
    local monsterConfig = self.PVEConfig:getMonsterConfig(self.monsterId)
    local baseMonsterIds= string.split(monsterConfig.monster_team,";")
    local  monsterBaseConfig = self.PVEConfig:getBaseMonsterConfig(baseMonsterIds[1])
    --怪物图片
    local pngName = monsterConfig.pic or monsterBaseConfig.pic or ""
    local pic = CCLoadSprite:createSprite(pngName..".png")
    CCCommonUtilsForLua:call('setSpriteMaxSize',  pic, 400, true)
    self.ui.m_nodeMonster:removeAllChildren()
    self.ui.m_nodeMonster:addChild( pic)

    --怪物血条
    local maxBlood = tonumber(monsterConfig.soldier_number or monsterBaseConfig.soldier_number or 0)--最大血量
    local curBlood = tonumber(self.monsterHp or maxBlood)--当前血量
    local greenPro = curBlood/maxBlood
    local rectGreen =  self.ui.m_clipGreen:getClippingRegion()
    rectGreen.width = 270 * greenPro
    self.ui.m_clipGreen:setClippingRegion(rectGreen)
    self.ui.m_lbBlood:setString(curBlood.."/"..maxBlood)

    --怪物描述
    local lv = monsterConfig.level_show or monsterBaseConfig.level_show or ""
    local nameStr = monsterConfig.name or monsterBaseConfig.name
    self.ui.m_lbTitle:setString(getLang(nameStr) .. " Lv." .. lv)
    local desc = getLang(monsterConfig.desc or monsterBaseConfig.desc)
    self.ui.m_lbZhanli:setString(CC_CMDITOA(monsterConfig.power))
    self.ui.m_lbExp:setString(CC_CMDITOA(monsterConfig.victory_experience))
    self.ui.m_lbDesc:setString(desc)
    self:addDescContent(desc)
    self.suggestPower = atoi(monsterConfig.power)
    --可能获得的奖励
    self.rewardId = monsterConfig.reward or monsterConfig.attack_reward
    -- TableViewSmoker:createView(self.ui, "m_nodeTableView", "game.PVE2023.PVEBuild.View.PVEBuildExchangeCell", 0, 5, "PVEBuildExchangeCell")
    --兵种标记
    if monsterConfig.tag_show then
        local tagIds = string.split(monsterConfig.tag_show,";")
        PVEMapCtl:setFlagIcon(self.ui.m_nodeflag, tagIds, self.PVEConfig)
        self.ui.m_lbLv:setString(getLang("52631474", #tagIds))
    end
   
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn,getLang("52630570"))
    self.monsterConfig = monsterConfig
    self:getRewardBack()
end

function PVEMonsterPopView:addDescContent(desc)
    self.ui.m_layerDes:setVisible(true)
    self.ui.m_layerDes:removeAllChildren()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerDes:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerDes:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(desc, "Helvetica", 14, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(134, 125, 125))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function PVEMonsterPopView:getRewardBack()
	if not self.rewardId  or   self.rewardId  == "" then return end
    local rwdData = GlobalData:call("getCachedRewardData",  self.rewardId )
    rwdData = arrayToLuaTable(rwdData)  
    if  table.isNilOrEmpty(rwdData) and  not self.isReqReward then
        GlobalData:call("checkAndRequestRewardData", self.rewardId)
        self.isReqReward = true
        return
    end
    local monsterConfig =  self.monsterConfig
    if not string.isNilOrEmpty(monsterConfig.victory_experience) then
        table.insert(rwdData, 1, {
            type = tostring(RewardTypeConfig.R_GOODS),
            value = {
                id = '36012557',
                num = tonumber(monsterConfig.victory_experience),
            }
        })
    end 
    local finalRw = self:mergeReward(rwdData)
    PVEMapBuildCtl:addItemNode(self.ui.m_nodeItem, finalRw, 0)
end

function PVEMonsterPopView:mergeReward(rwdData)
    local mapRw = {}
    for k, v in ipairs(rwdData) do
        mapRw[tostring(v.value.id)] = v
    end

    local finalRw = {}
    for k, v in pairs(mapRw) do
        v.value.num = -1
        v.itemId = v.value.id
        v.num = v.value.num
        v.type = v.type == "7" and 0 or 5
        table.insert(finalRw, v)
    end

    table.sort(finalRw, function(a, b)
        return atoi(a.value.id) > atoi(b.value.id)
    end)

    return finalRw
end

function PVEMonsterPopView:refreshUI(tbl)
  
    self.dstMarchSize = tbl and tonumber(tbl.dstMarchSize or 0) or  self.dstMarchSize
    self.teamInfo = tbl and tbl.teamInfo or self.teamInfo
    
    --我的行军时间
    self.marchNeedTime = tbl and tonumber(tbl.marchNeedTime) or  self.marchNeedTime
    if self.maxUsers <= 1 then
        return
    end
    local teamInfo = self.teamInfo
    self.teamId = teamInfo.id
    if teamInfo.marchNeedTime and not self.myArrivateTime then
        --预估我行军到达的时间
        self.myArrivateTime = getTimeStamp() + tonumber(tbl.marchNeedTime)
    end
    --队伍结束时间
    self.fightTime = tonumber(teamInfo.fightTime or 0)/1000
    --队伍创建时间
    self.createTime = tonumber(teamInfo.createTime or 0)/1000
    --集结队伍是否创建
    local memberPicInfo = teamInfo.memberPicInfo or {}
    self.ui.m_nodeGroup:setVisible(true)
    --头像
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local info_uid = playerInfo:getProperty("puid")
   
    if  string.isNilOrEmpty(self.teamId) then
        --队伍没被创建
        self.stateUI = TEAM_STATE.NOT_CREATE
    elseif not string.isNilOrEmpty(teamInfo.leaderUid) and teamInfo.leaderUid == info_uid then
        --创建队伍了,有队长,队长是我
        self.stateUI = TEAM_STATE.IS_LEADER
    elseif not table.isNilOrEmpty(memberPicInfo) then
         --创建队伍了,有队长,队长不是我,有成员
        local ismember = false
        for i,v in ipairs(memberPicInfo) do
            if info_uid == v.uid then
                ismember = true
                break
            end
        end
        if ismember then
           --我是成员
            self.stateUI = TEAM_STATE.IS_MEMBER
        elseif #memberPicInfo == self.maxUsers - 1 then
            --我不是成员 但是满员了
            self.stateUI = TEAM_STATE.NOT_MEMBER_FULL
        else
            --没满员  能加入
            self.stateUI = TEAM_STATE.CAN_ADD
        end
    else
        --没满员  能加入
        self.stateUI = TEAM_STATE.CAN_ADD
    end
    self:setTeamUI()
   
end
    
function PVEMonsterPopView:setTeamUI()
    local teamInfo = self.teamInfo
    local memberPicInfo = teamInfo.memberPicInfo or {}
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myPic = playerInfo:getProperty("pic")
    local myPicVer = playerInfo:getProperty("picVer")
    local myUid = playerInfo:getProperty("puid")
    local myPicfraId = playerInfo:getProperty("picfraId")
    local myArmyId =  PVEDataCtl:getArmyId()
    local myPower = PVEDataCtl:getPower()
    local memberCount = 0
    local memberList = {}

    local clonePlayerNum = 0
    for i,v in ipairs(memberPicInfo) do
        if v.clonePlayer then
            clonePlayerNum = clonePlayerNum + 1
        end
    end
  
    local function setMemberInfo(teamId,leaderUid,uid,pic,picVer,armyId,arriveTime,power,roleInfo)
        local info = {teamId = teamId,leaderUid = leaderUid,uid =  uid,
        pic =  pic,picVer = picVer,armyId = armyId,
        arriveTime = tonumber(arriveTime)/1000,power = tonumber(power),text = "52630564",roleInfo = roleInfo}
        if  self.stateUI == TEAM_STATE.IS_LEADER then
            info.isLeaderUI = true
        end
        table.insert(memberList,info)
        memberCount = memberCount + 1
    end
    if not string.isNilOrEmpty(teamInfo.id) then
        local roleInfo = {name = teamInfo.leaderName,power = teamInfo.leaderPower,curToops = teamInfo.curToops,hurtToops = teamInfo.hurtToops,equip = teamInfo.equip ,level = teamInfo.level,armyId = teamInfo.leaderArmyId}
        setMemberInfo(teamInfo.id,teamInfo.leaderUid,teamInfo.leaderUid,teamInfo.leaderPic,teamInfo.leaderPicVer,
        teamInfo.leaderArmyId,teamInfo.leaderArriveTime,teamInfo.leaderPower,roleInfo)
    end

    if not table.isNilOrEmpty(memberPicInfo) then
        table.sort(memberPicInfo, function(a, b)
            return atoi(a.arriveTime) < atoi(b.arriveTime)
        end)
        local clonePlayerIndex = 0
        for i,v in ipairs(memberPicInfo) do
            local roleInfo = {name = v.name,power = v.power,curToops = v.curToops,hurtToops = v.hurtToops,equip = v.equip ,level = v.level,armyId = v.armyId}
            if v.clonePlayer then
                clonePlayerIndex = clonePlayerIndex + 1
                roleInfo.clonePlayerIndex = clonePlayerIndex
                roleInfo.name = teamInfo.leaderName
                v.uid = teamInfo.leaderUid
            end
            setMemberInfo(teamInfo.id,teamInfo.leaderUid,v.uid,v.pic,v.picVer,
            v.armyId,v.arriveTime,v.power,roleInfo)
        end
    end
    local btnTxt = ""
    local isBtnEnable = false
    if  self.stateUI == TEAM_STATE.NOT_CREATE then
        setMemberInfo(nil,nil,myUid,myPic,myPicVer,myArmyId,0,myPower)
        btnTxt = "52630555"--开集结
        isBtnEnable = true
    
    elseif self.stateUI == TEAM_STATE.IS_LEADER then
        btnTxt = "52630567"--集结中
    elseif self.stateUI == TEAM_STATE.IS_MEMBER then
        btnTxt = "52630567"--集结中
    elseif self.stateUI == TEAM_STATE.NOT_MEMBER_FULL  then
        btnTxt = "52630562"--加入集结
    elseif self.stateUI == TEAM_STATE.CAN_ADD then
        setMemberInfo(teamInfo.id,teamInfo.leaderUid,myUid,myPic,myPicVer,myArmyId,0,myPower)
        btnTxt = "52630562"--加入集结
        isBtnEnable = true
    end
    self.memberList = memberList
    local cloneMaxNum = PVEDataCtl:getPveBattleUserCloneMax()
    local leftCloneNum = math.max(0, cloneMaxNum-clonePlayerNum)
    --需要有空的槽位
    if #memberList < self.maxUsers then
        for i = #memberList + 1,self.maxUsers do
            local info = {}
            if leftCloneNum > 0 and self.stateUI == TEAM_STATE.IS_LEADER then
                leftCloneNum = leftCloneNum - 1
                info.canClone = true
                info.clonePlayerNum = clonePlayerNum
                info.parentIns = self
            end
            table.insert(memberList,info)
        end
    end
   
    TableViewSmoker:refreshTableView(self.ui, "m_listTableView", memberList)
   
    --按钮
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn,getLang(btnTxt))
    self.ui.m_btn:setEnabled(isBtnEnable)
    self.ui.m_btnDismiss:setVisible(self.stateUI == TEAM_STATE.IS_MEMBER or self.stateUI == TEAM_STATE.IS_LEADER)
    if self.stateUI ~= TEAM_STATE.NOT_CREATE then
       --进度条倒计时
       --显示倒计时
       if getTimeStamp() < self.fightTime then
           if not  self.entry then
               self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
                self:onUpdateTime(dt)
                end, 1, false))
           end
          
        end
        self:onUpdateTime(0)
    end
   
    self.ui.m_nodePro:setVisible( self.stateUI ~= TEAM_STATE.NOT_CREATE)
   
    --战斗力推荐
    self:setGroupValue(memberCount)
end
function PVEMonsterPopView:setGroupValue(memberCount)
    self.ui.m_nodePower:removeAllChildren()
    local totalPower = self:getTotalPower()
   
    local monsterConfig = self.PVEConfig:getMonsterConfig(self.monsterId)
    local isLower = totalPower < tonumber(monsterConfig.power)
    local powerDesc = "<s 14><c AAA8A8FF>"..getLang("52630558",memberCount,self.maxUsers,CC_CMDITOA(totalPower))
    if isLower then
        powerDesc = "<s 14><c AAA8A8FF>"..getLang("52630558",memberCount,self.maxUsers,"<c ff0000ff>"..CC_CMDITOA(totalPower)) .. getLang("52630554")
    end
    local contentLabel = IFHyperlinkText:call("create",powerDesc,cc.size(450,0), false, false)
    contentLabel:setAnchorPoint(ccp(0,1))
    self.ui.m_nodePower:addChild(contentLabel)
end
function PVEMonsterPopView:onUpdateTime(dt)
    local leftTime =  self.fightTime - getTimeStamp()
    local HP_BAR_WIDTH = 400
    local rect = self.ui.m_clipTime:getClippingRegion()
    local pro = 0
    local allTime = self.fightTime - self.createTime
    if leftTime > 0 and not self:isCanFightNow() then
        self.ui.m_lbTime:setString(getLang("52630567")..":"..CC_SECTOA(leftTime))
        pro = ( getTimeStamp() -  self.createTime)/ allTime
    else
        self.ui.m_btnDismiss:setVisible(false)
        if self.fightTime > 0 then
            pro = 1
            self.ui.m_lbTime:setString(getLang("52630564"))        
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("2910512"))--战斗中
            self.ui.m_btn:setEnabled(false)
            if  self.entry then
                self:getScheduler():unscheduleScriptEntry(self.entry)
                self.entry = nil
            end
        end
       
    end
    rect.width = HP_BAR_WIDTH * pro
    self.ui.m_clipTime:setClippingRegion(rect)
end
function PVEMonsterPopView:getTotalPower()
    if  table.isNilOrEmpty(self.memberList)  then
        return 0
    end
    local total = 0
    for i,v in ipairs( self.memberList) do
        if v.power then
            total = total + tonumber(v.power)
        end
    end
    return total
end
function PVEMonsterPopView:isCanFightNow()
    if  table.isNilOrEmpty(self.teamInfo) or table.isNilOrEmpty(self.teamInfo.memberPicInfo) then
        return false
    end
    local isLeaderArrive = getTimeStamp() >= tonumber(self.teamInfo.leaderArriveTime)/1000 
    if not isLeaderArrive then
        return false
    end
    local isMembersArrive = true
    if #self.teamInfo.memberPicInfo < self.maxUsers - 1 then
        isMembersArrive = false
    end
    for i=1,self.maxUsers - 1 do
        local info = self.teamInfo.memberPicInfo[i]
        if info then
            if getTimeStamp() < tonumber(info.arriveTime)/1000  then
                isMembersArrive = false
            end
        end
    end

    if  isMembersArrive then
        return true
    end
    return getTimeStamp() >= self.fightTime 
end

--攻击
function PVEMonsterPopView:onClickBtn()
    local function doReq()
        if self.maxUsers <= 1 then
            -- 攻打
            local function callBack()
                local instance = PVEMapController:call("getInstance")
                instance:call("reqMyMarchCommand", self.cityIndex, PVEMapConst.MarchType.PVE_WORLD_FIGHT)
                self:closeUI()
            end
            if   self.monsterConfig.restore_full_blood and self.monsterConfig.restore_full_blood == "1" 
                 and self.dstMarchSize and  self.dstMarchSize > 0 then
                --restore_full_blood =1 回血的怪物
                PVEMapCtl:showMarchSecondConfim(self.dstMarchSize,callBack)
                return
            end 
            if self.suggestPower > PVEDataCtl:getPower() and self.monsterConfig.restore_full_blood == "1" then
                local warningTips = getLang('52630026')
                YesNoDialog:call("showYesNoFun", warningTips, cc.CallFunc:create(callBack), getLang("confirm"), nil, getLang("cancel_btn_label"))
            else
                callBack()
            end
            return
        end
        --集结
        if self.stateUI == TEAM_STATE.NOT_CREATE then
            local view = Drequire("game.PVE2023.PVETeamChooseTime"):create(self.cityIndex, self.marchNeedTime)
            PopupViewController:addPopupView(view)
        elseif self.stateUI == TEAM_STATE.CAN_ADD then
            local instance = PVEMapController:call("getInstance")
            instance:call("reqJoinTeamCommand", self.cityIndex, self.teamId)
        end
    end
    --装备 或 背包 达到上限后 必须丢弃才能与地图交互
    local isBagFull = require("game.PVE2023.PveBag.PVEBagCtl").getInstance():checkBagFull()
    local isEquipmentFull = PveEquipmentMgr.getInstance():getEquipQuery():checkReachedMaximum()
    if not isBagFull and not isEquipmentFull then
        --装备  和 背包 都没满
        doReq()
        return
    end
    local tip = ""
    if isBagFull and isEquipmentFull then
        --52631176=背包和装备满了，请丢弃部分后再行动
        tip = "52631176"
    elseif isBagFull then
        --52631171=背包已满，请丢弃部分后再行动
        tip = "52631171"
    elseif isEquipmentFull then 
        --52631172=装备背包已满，请丢弃部分后再行动
        tip = "52631172"
    end
    YesNoDialog:call("showYesNoFun", getLang(tip), 
    cc.CallFunc:create(doReq), getLang("confirm"), nil, getLang("cancel_btn_label"))
end
function PVEMonsterPopView:onClickBtnDismiss()
    --解散队伍 或 退出队伍
    local text = ""
    if self.stateUI == TEAM_STATE.IS_LEADER then
        --解散队伍？
        text = "52630560"
    elseif self.stateUI == TEAM_STATE.IS_MEMBER then
        --退出队伍？
        text = "52630561"
    end
    local instance = PVEMapController:call("getInstance")
     --二次确认 解散队伍？
     local text = getLang(text)
     local function confirmFunc()
           if self.stateUI == TEAM_STATE.IS_LEADER then
            PVEMapCtl:reqTeamDismiss(self.teamId)
            PopupViewController:call("removePopupView", self)
           elseif self.stateUI == TEAM_STATE.IS_MEMBER then
              PVEMapCtl:reqTeamLeave(self.teamId)
           end
    end
     local view = YesNoDialog:show(text, confirmFunc)
     YesNoDialog:showCancelButton(view)
end
function PVEMonsterPopView:pushTeam(tbl)
    if not tbl.id  then
        return 
    end
    dump(tbl,"PVEMonsterPopView:pushTeam-------")
    local type = tonumber(tbl.type)
    if type ==  PUSH_TYPE.TEAM_CREATE then
       --判断是否是当前点创建的队伍
       if tonumber(tbl.targetId) ==  self.cityIndex then
          self.teamInfo = tbl
          self:refreshUI()
       end
       return
    end
    --判断推送的消息是否是自己的队伍
    if  not self.teamInfo or tbl.id ~=  self.teamInfo.id then
        return
    end
    if type ==  PUSH_TYPE.TEAM_ADD then
        self.teamInfo.id = tbl.id
        table.insert( self.teamInfo.memberPicInfo,tbl)
    elseif type ==  PUSH_TYPE.TEAM_LEAVE or type ==  PUSH_TYPE.TEAM_KICK then
        for i,v in ipairs(self.teamInfo.memberPicInfo) do
            if v.uid == tbl.uid then
                table.remove(self.teamInfo.memberPicInfo,i)
                break
            end
        end
    elseif type ==  PUSH_TYPE.TEAM_DELETE then
        --关闭界面 flag = true 自己在队伍中
        if (tbl.flag and  tbl.flag == "1") then
            self:closeUI()
            return
        end
        if self.teamInfo.id == tbl.id then
           --不在队伍中但是打开了这个点的集结界面
            --52630571=该队伍已解散
            LuaController:flyHint("", "", getLang("52630571"))
           self:closeUI()
        end
        return
    end
    self:refreshUI()
end
function PVEMonsterPopView:closeUI()
    PopupViewController:call("removePopupView", self)
end

function PVEMonsterPopView:updateYesNoViewNum()
    self.yesNoViewNum = 0
end

function PVEMonsterPopView:onEnter()
    gNotifierCenter:listen("MSG_PVE_WORLD_GET_DETAIL", self.refreshUI, self)
    gNotifierCenter:listen("MSG_PVE_TEAM_PUSH", self.pushTeam, self)
    registerScriptObserver(self, self.updateYesNoViewNum, 'MsgCloseYesNoDialog2')  
    registerScriptObserver(self, self.getRewardBack, 'MSG_GET_REWARD_DETAIL_BACK')  
    self:setMonsterUI()
    PVEMapCtl:reqPointDetail( self.cityIndex)
end
function PVEMonsterPopView:onExit( ... )
	-- body
	gNotifierCenter:ignore("MSG_PVE_WORLD_GET_DETAIL", self.refreshUI, self)
    gNotifierCenter:ignore("MSG_PVE_TEAM_PUSH", self.pushTeam, self)
    
    if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "MsgCloseYesNoDialog2")
end
function PVEMonsterPopView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        return true
    end
    
    return false
end
function PVEMonsterPopView:onTouchMoved(x, y)
end
function PVEMonsterPopView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        self:closeUI()
    end
end


return PVEMonsterPopView
