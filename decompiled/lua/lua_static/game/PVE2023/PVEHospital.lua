--pve医院界面治疗界面
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()

--pve 主ui
local PVEHospital = class("PVEHospital", function()
    return PopupBaseView:create()
end)

function PVEHospital:ctor(cityIndex, tbl)
    --save the params
    self.cityIndex = cityIndex
    self.buildInfo = tbl.buildInfo
    self.dstMarchSize = tonumber(tbl.dstMarchSize or 0 )
end

function PVEHospital:create(cityIndex, tbl)
   
    local view = PVEHospital.new(cityIndex, tbl)
    Drequire("game.PVE2023.PVEHospital_ui"):create(view)
    if view:initNode() then
        return view
    end
end

function PVEHospital:initNode()
    registerTouchHandler(self)
    self:createDonationSlider()
    self:refreshNode()
    return true
end

function PVEHospital:refreshNode()
    --描述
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
    self.ui.m_nodeBuild:addChild( pic)
    CCCommonUtilsForLua:call('setSpriteMaxSize',  pic, 220, true)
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
    self.ui.m_lbTeamBattle:setString("x1")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_healBtn, getLang("102147"))
    --消耗道具
    local healOneUse = string.splitNSep(config.para3,"|;")
    self.healOneUse = healOneUse
    local maxHealNum = self:getMaxHealCount()--单次最大治疗数量
    self.m_slider:setMaximumValue(maxHealNum)
    self.ui.m_pLbHealInfo:setString(getLang("52630531",PVEDataCtl:getHurtToops(),config.para1))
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
function PVEHospital:getMaxHealCount()
    --取 伤兵数,配置的上限,资源可支持的 最小值
    if table.isNilOrEmpty(self.healOneUse) then
        return 0 
    end
    ----para1单次最大治疗数量
    local min = math.min( tonumber(self.config.para1),PVEDataCtl:getHurtToops())
    for i,v in ipairs( self.healOneUse) do
        local useCount = tonumber(v[2])
        local itemId = v[1]
        local haveCount = getToolCount(itemId)
        local num = math.floor(haveCount/useCount)
        if num < min then
            min = num
        end
    end
    return min
end
function PVEHospital:refreshSlider()
    if table.isNilOrEmpty(self.healOneUse) then
        return
    end
    local enoughCount = 0
    for i,v in ipairs( self.healOneUse) do
        local useCount = tonumber(v[2])
        local itemId = v[1]
        local count = self.curSliderNum * useCount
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
     local healOneTime = tonumber(self.config.para2)/1000
     self.ui.m_lbHealTime:setString(format_time(healOneTime * self.curSliderNum) )
end


function PVEHospital:createDonationSlider()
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

function PVEHospital:onSubClick()
   
    local sliderValue = self.m_slider:getValue() - 1
    sliderValue = math.max(0,sliderValue)
    self.curSliderNum = sliderValue
    self.m_slider:setValue(sliderValue)
    self:refreshSlider()
end

function PVEHospital:onAddClick()
    local sliderValue = self.m_slider:getValue() + 1
    sliderValue = math.min( self.maxHealNum,sliderValue)
    self.curSliderNum = sliderValue
    self.m_slider:setValue(sliderValue)
    self:refreshSlider()
end


function PVEHospital:onEnter()
   
end

function PVEHospital:onExit()
   
end

function PVEHospital:onClickHeal()
    local function callBack()
        local healCount =  self.curSliderNum
        local instance = PVEMapController:call("getInstance")
        instance:call("reqHealCommand", self.cityIndex, healCount)
        self:call("closeSelf")
    end
    if  self.dstMarchSize and  self.dstMarchSize > 0 then
        PVEMapCtl:showMarchSecondConfim(self.dstMarchSize,callBack)
        return
    end
    callBack()
  
end

function PVEHospital:onTouchBegan(x, y)
    if not touchInside(self.ui.m_bg, x, y) then
        return true
    end

    return false
end

function PVEHospital:onTouchMoved(x, y)

end

function PVEHospital:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        self:call("closeSelf")
    end
end

return PVEHospital