--pve医院界面治疗中
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()

--pve 主ui
local PVEHospitalHealing = class("PVEHospitalHealing", function()
    return PopupBaseView:create()
end)

function PVEHospitalHealing:ctor(cityIndex, buildInfo,selfHealTimeData)
    --save the params
    self.cityIndex = cityIndex
    self.buildInfo = buildInfo
    self.healInfo =  buildInfo.healInfo.heals
    self.selfHealTimeData = selfHealTimeData
end

function PVEHospitalHealing:create(cityIndex, buildInfo,selfHealTimeData)
    local view = PVEHospitalHealing.new(cityIndex, buildInfo,selfHealTimeData)
    Drequire("game.PVE2023.PVEHospitalHealing_ui"):create(view)
    if view:initNode() then
        return view
    end
end
function PVEHospitalHealing:initNode()
    registerTouchHandler(self)
    tolua.cast(self.ui.m_clipHealTime, "cc.ClippingRectangleNode")
    self:refreshNode()
  
    return true
end
function PVEHospitalHealing:refreshNode()
    local buildInfo = self.buildInfo
    local config = PVEMapCtl:getPVEConfig():getCarrierConfig(buildInfo.buildId)
    if not config then
        return 
    end
    self.config = config
    --建筑图标
    self.ui.m_nodeBuild:removeAllChildren()
    local posunstr = buildInfo.buildState ==  PVEMapConst.BUILD_STATE.DONATE and "_posun" or ""
    local pic = CCLoadSprite:createSprite(config.icon..posunstr..".png")
    CCCommonUtilsForLua:call('setSpriteMaxSize',  pic, 220, true)
    self.ui.m_nodeBuild:addChild( pic)
    
    --描述
    local desc = getLang("52630521",config.level).."\n"
                ..getLang(config.desc)
    self.ui.m_lbDes:setString(desc)
    --建筑名称
    self.ui.m_lbName:setString(getLang(config.name))
    --坐标
    local instance = PVEMapController:call("getInstance")
    local point = instance:call("getTilePtByIndex", self.cityIndex)
    self.ui.m_lbCoordinate:setString(string.format("(%d,%d)", point.x, point.y))
    self.ui.m_lbPersons:setString(getLang("52630532",#self.healInfo,config.max_user))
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
function PVEHospitalHealing:onUpdateTime(dt)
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

function PVEHospitalHealing:showHeads()
    local memberList = {}
    for i,v in ipairs(self.healInfo) do
        local info = {uid = v.uid, pic = v.pic, name = v.name, picVer = tonumber(v.picVer), arriveTime = tonumber(v.healEndTime)/1000 ,text = "52630535"}
        table.insert(memberList,info)
      
    end
    self.ui:setTableViewDataSource("m_headList", memberList)
end
function PVEHospitalHealing:onEnter()
   
end

function PVEHospitalHealing:onExit()
    if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function PVEHospitalHealing:onConfirm()
    if self.selfHealTimeData  and getTimeStamp() >= self.selfHealTimeData.endT then
        --治疗完成
        PVEMapCtl:reqHealFinish()
    end
    PopupViewController:call("removePopupView", self)
end

function PVEHospitalHealing:onCancelHeal()
      --二次确认 提前结束治疗？
      local text = getLang("52630537")
      local function confirmFunc()
            PVEMapCtl:reqHealFinish()
            PopupViewController:call("removePopupView", self)
      end
      local view = YesNoDialog:show(text, confirmFunc)
      YesNoDialog:showCancelButton(view)
end

function PVEHospitalHealing:onTouchBegan(x, y)
    if not touchInside(self.ui.m_bg, x, y) then
        return true
    end

    return false
end

function PVEHospitalHealing:onTouchMoved(x, y)

end

function PVEHospitalHealing:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        self:call("closeSelf")
    end
end

return PVEHospitalHealing