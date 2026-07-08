--pve治疗模块
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()

local PVEBuildTreatView = class("PVEBuildTreatView", function()
    return cc.Node:create()
end)

function PVEBuildTreatView:create(params)
    local view = PVEBuildTreatView.new()
    Drequire("game.PVE2023.PVEBuild.View.PVEBuildTreatView_ui"):create(view)
    if view:initNode(params) then
        return view
    end
end

function PVEBuildTreatView:initNode(params)
    self.parent = params.parent
    self.model = params.model
    self.cityIndex = params.cityIndex
    self.buildConfig = self.model.buildConfig
    self.moduleConfig = self.model.moduleConfig
    self.data = self.model.allData
    
    self:refreshUI()
    return true
end

function PVEBuildTreatView:refreshUI()
    --描述
    local desc = getLang("52630521",self.buildConfig.level).."\n"
                ..getLang(self.buildConfig.desc)
    self.parent.ui.m_lbDes:setString(desc)

    self.healInfo = self.data.buildInfo.healInfo or {}
    self.heals = self.healInfo.heals or {}
    self.selfHealTimeData = nil
    if not table.isNilOrEmpty(self.heals) then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local myUid = playerInfo:getProperty("puid") 
        local isSelfHealing = false
        for i,v in ipairs(self.heals) do
           if v.uid == myUid then
              isSelfHealing = true
              self.selfHealTimeData = {startT = tonumber(v.healTime/1000) ,endT = tonumber(v.healEndTime/1000),healToops = tonumber(v.healToops or 0)}
              break
           end
        end
       
        local maxUser = tonumber(self.buildConfig.max_user)
        if isSelfHealing or maxUser == #self.heals then
            --治疗队伍中有我 or  没有我满员
            --治疗中界面
            self:setNode2View()
            return
        end
    end
    self:setNode1View()
end

function PVEBuildTreatView:setNode1View()
    self.ui.m_node1:setVisible(true)
    self.dstMarchSize = atoi(self.data.dstMarchSize)
    self:createDonationSlider()
    self.ui.m_lbTeamBattle:setString("X1")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_healBtn, getLang("102147"))
    --消耗道具
    local healOneUse = string.splitNSep(self.moduleConfig.unit_consume,"|;")
    self.healOneUse = healOneUse
    local maxHealNum = self:getMaxHealCount()--单次最大治疗数量
    self.m_slider:setMaximumValue(maxHealNum)
    self.ui.m_lbSpe:setString(getLang("52630531",PVEDataCtl:getHurtToops(),self.moduleConfig.unit_limit))
    self.maxHealNum = maxHealNum

     for i=1,4 do
        local info = healOneUse[i]
         self.ui["m_res"..i]:setVisible(info ~= nil)
        if info then
           local itemData = {
               type = 0,
               itemId = info[1],
            }
           LibaoCommonFunc.createItemInfoShow(itemData, self.ui["m_nodeItem"..i], 40, nil, nil, nil, true)
           local count = 0
           self.ui["m_lbRes"..i]:setString( count.."/"..getToolCount(info.itemId))
        end
     end
     self.m_slider:setValue(maxHealNum)
     self:refreshSlider()
end
function PVEBuildTreatView:getMaxHealCount()
    --取 伤兵数,配置的上限,资源可支持的 最小值
    if table.isNilOrEmpty(self.healOneUse) then
        return 0 
    end
    ----para1单次最大治疗数量
    local min = math.min( atoi(self.moduleConfig.unit_limit),PVEDataCtl:getHurtToops())
    for i,v in ipairs( self.healOneUse) do
        local useCount = tonumber(v[2])
        local itemId = v[1]
        local haveCount = getToolCount(itemId)
        local num = math.floor(haveCount / useCount) * 100
        if num < min then
            min = num
        end
    end
    return min
end
function PVEBuildTreatView:refreshSlider()
    if table.isNilOrEmpty(self.healOneUse) then
        return
    end
    local enoughCount = 0
    for i,v in ipairs( self.healOneUse) do
        local useCount = tonumber(v[2])
        local itemId = v[1]
        local count = math.ceil(self.curSliderNum / 100) * useCount
        local haveCount = getToolCount(itemId)
        self.ui["m_lbRes"..i]:setString( count.."/"..haveCount)
        local isEnough =  haveCount >= count
        self.ui["m_lbRes"..i]:setColor(not isEnough and ccc3(255,0,0) or ccc3(170,168,168))
        if isEnough then
            enoughCount = enoughCount + 1
        end
    end
    

    local proStr = self.curSliderNum
    self.ui.m_lbResourcePercent:setString( proStr)
    local isEnabled = enoughCount == #self.healOneUse and self.curSliderNum > 0
    self.ui.m_healBtn:setEnabled(isEnabled)
      --治疗时间
     --单个士兵治疗时间ms
     local healOneTime = tonumber(self.moduleConfig.unit_consume_time)/1000
     local isEffectActive = PVEDataCtl:isEffectActiveInBuild(6819, self.buildConfig.type)
     local consumeTime = 0
     if isEffectActive then 
        consumeTime = math.ceil(healOneTime * self.curSliderNum / (1+PVEDataCtl:getEffectValueByNum(6819)/100))
     else
        consumeTime = healOneTime * self.curSliderNum
     end
     self.ui.m_lbHealTime:setString(format_time(consumeTime) )
end

function PVEBuildTreatView:createDonationSlider()
    local sliderW = 500
    local sliderBg = CCLoadSprite:call("createScale9Sprite", "PVE_progress_04.png")
  
    sliderBg:setContentSize(CCSize(sliderW, 28))

    local proSp = CCLoadSprite:call("createSprite", "PVE_progress_02.png")
    local thuSp = CCLoadSprite:call("createSprite", "PVE_progress_01.png")

    self.m_slider = CCSliderBar:call("createSlider", sliderBg, proSp, thuSp)
    self.m_slider:setMinimumValue(0.0)
    self.m_slider:setMaximumValue(1000)
    self.m_slider:call("setProgressScaleX", sliderW / proSp:getContentSize().width)
    self.m_slider:setAnchorPoint(ccp(0, 0.5))
    self.ui.m_nProgress:addChild(self.m_slider)
    self.ui.m_nProgress:setScale(0.75)
    local function valueChanged(pSender)
        if nil == pSender then
            return
        end       
        self.curSliderNum = math.floor(pSender:getValue())
        self:refreshSlider() 
    end
    self.m_slider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
end

function PVEBuildTreatView:onSubClick()
   
    local sliderValue = self.m_slider:getValue() - 1
    sliderValue = math.max(0,sliderValue)
    self.curSliderNum = sliderValue
    self.m_slider:setValue(sliderValue)
    self:refreshSlider()
end

function PVEBuildTreatView:onAddClick()
    local sliderValue = self.m_slider:getValue() + 1
    sliderValue = math.min( self.maxHealNum,sliderValue)
    self.curSliderNum = sliderValue
    self.m_slider:setValue(sliderValue)
    self:refreshSlider()
end

function PVEBuildTreatView:setNode2View()
    self.ui.m_node2:setVisible(true)
    tolua.cast(self.ui.m_clipHealTime, "cc.ClippingRectangleNode")
    self.ui.m_lbPersons:setString(getLang("52630532",#self.heals,self.buildConfig.max_user))
    --治疗中的人
    self:showHeads()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang("190015"))
    --治疗时间剩余进度条
    self.ui.m_nodePro:setVisible(self.selfHealTimeData ~= nil)
    self.ui.m_btnCancenHeal:setVisible(self.selfHealTimeData and getTimeStamp() < self.selfHealTimeData.endT )
   
    if self.selfHealTimeData  then
        --显示倒计时
        self.timeInterval = 0--时间间隔记录
        self.dialogIndex = 0--展示的dialogindex 
        if getTimeStamp() < self.selfHealTimeData.endT then
            self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
                self:onUpdateTime(dt)
                end, 1, false))
        end
        self:onUpdateTime(0)
    end
end

function PVEBuildTreatView:onUpdateTime(dt)
    --每隔3秒循环展示    52630033=治疗士兵数：{0}， 52630533=治疗中{0}
    self.timeInterval =  self.timeInterval + dt
    if  self.timeInterval >= 3 then
        self.timeInterval = 0
        self.dialogIndex =  (self.dialogIndex + 1)%2
    end
    local leftTime = self.selfHealTimeData.endT - getTimeStamp()
    local HP_BAR_WIDTH = 400
    local rect = self.ui.m_clipHealTime:getClippingRegion()
    local pro = 0
    local healToops = self.selfHealTimeData.healToops
    if leftTime > 0 then
        local  allTime = self.selfHealTimeData.endT - self.selfHealTimeData.startT
        pro = (getTimeStamp() - self.selfHealTimeData.startT)/ allTime
        --进度条上展示的dialog
        local text = getLang("52630533").." "..CC_SECTOA(leftTime)
        if self.dialogIndex == 1 then
            text = getLang("52630033", math.floor(healToops * pro).."/"..healToops)
        end
        self.ui.m_lbTime:setString(text)
    else
        --已完成
        pro = 1
        self.ui.m_lbTime:setString(getLang("52630033", healToops.."/"..healToops))        
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang("52630536"))
        self.ui.m_btnCancenHeal:setVisible(false)
        if  self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
    end
    rect.width = HP_BAR_WIDTH * pro
    self.ui.m_clipHealTime:setClippingRegion(rect)
end

function PVEBuildTreatView:showHeads()
    local memberList = {}
    for i,v in ipairs(self.heals) do
        local info = {uid = v.uid, pic = v.pic, name = v.name, picVer = tonumber(v.picVer), arriveTime = tonumber(v.healEndTime)/1000 ,text = "52630535"}
        table.insert(memberList,info)
      
    end
    self.ui:setTableViewDataSource("m_headList", memberList)
end

function PVEBuildTreatView:onConfirm()
    if self.selfHealTimeData  and getTimeStamp() >= self.selfHealTimeData.endT then
        --治疗完成
        PVEMapCtl:reqHealFinish()
    end
    gNotifierCenter:trigger("MSG_PVEBuildCommonView_closeSelf")
end

function PVEBuildTreatView:onCancelHeal()
      --二次确认 提前结束治疗？
      local text = getLang("52630537")
      local function confirmFunc()
            PVEMapCtl:reqHealFinish()
            gNotifierCenter:trigger("MSG_PVEBuildCommonView_closeSelf")
      end
      local view = YesNoDialog:show(text, confirmFunc)
      YesNoDialog:showCancelButton(view)
end

function PVEBuildTreatView:onClickHeal()
    local function callBack()
        local healCount =  self.curSliderNum
        local instance = PVEMapController:call("getInstance")
        instance:call("reqHealCommand", self.cityIndex, healCount)
        gNotifierCenter:trigger("MSG_PVEBuildCommonView_closeSelf")
    end
    if  self.dstMarchSize and  self.dstMarchSize > 0 then
        PVEMapCtl:showMarchSecondConfim(self.dstMarchSize,callBack)
        return
    end
    callBack()
end

function PVEBuildTreatView:onEnter()
   
end

function PVEBuildTreatView:onExit()
    if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

return PVEBuildTreatView