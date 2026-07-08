--pve招募模块
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()

local PVEBuildRecruitView = class("PVEBuildRecruitView", function()
    return cc.Node:create()
end)

function PVEBuildRecruitView:create(params)
    local view = PVEBuildRecruitView.new(params)
    Drequire("game.PVE2023.PVEBuild.View.PVEBuildRecruitView_ui"):create(view)
    if view:initNode(params) then
        return view
    end
end
function PVEBuildRecruitView:initNode(params)
    self.parent = params.parent
    self.model = params.model
    self.cityIndex = params.cityIndex
    self.buildConfig = self.model.buildConfig
    self.moduleConfig = self.model.moduleConfig
    self.data = self.model.allData
    self:createDonationSlider()
    self:refreshNode(self.data)
    return true
end
function PVEBuildRecruitView:refreshNode(tbl)
    self.dstMarchSize = tonumber(tbl.dstMarchSize or 0)
    local remainInfo =  tbl.buildInfo.remainInfo
    if not self.buildConfig then
        return 
    end

    --描述
    local desc = getLang("52630521",self.buildConfig.level).."\n"
                 ..getLang("52630542",remainInfo.remainArmy,self.moduleConfig.unit_limit,self.moduleConfig.unit_time_add)
                 .."\n"..getLang(self.buildConfig.desc)
    self.parent.ui.m_lbDes:setString(desc)

    self.ui.m_lbTili:setString("x1")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRecruit, getLang("52630457"))

   
    local left = PVEDataCtl:getMaxToops() - PVEDataCtl:getCurToops() - PVEDataCtl:getHurtToops()
    self.m_slider:setMaximumValue(left)
    self.ui.m_lbSpe:setString(getLang("52630543",left))
    self.leftMax  = left
    --资源
    local recruitmentOneUse = string.splitNSep(self.moduleConfig.unit_consume,"|;")
    self.recruitmentOneUse = recruitmentOneUse
    for i=1,4 do
       local info = recruitmentOneUse[i]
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
    self:refreshSlider() 
   
end

function PVEBuildRecruitView:createDonationSlider()
    local sliderW = 500
    local sliderBg = CCLoadSprite:call("createScale9Sprite", "PVE_progress_04.png")
  
    sliderBg:setContentSize(CCSize(sliderW, 28))

    local proSp = CCLoadSprite:call("createSprite", "PVE_progress_02.png")
    local thuSp = CCLoadSprite:call("createSprite", "PVE_progress_01.png")

    self.m_slider = CCSliderBar:call("createSlider", sliderBg, proSp, thuSp)
    self.m_slider:setMinimumValue(0.0)
    self.m_slider:setMaximumValue(3000)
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
function PVEBuildRecruitView:onSubClick()
    local sliderValue = self.m_slider:getValue() - 1
    sliderValue = math.max(0,sliderValue)
    self.curSliderNum = sliderValue
    self.m_slider:setValue(sliderValue)
    self:refreshSlider(self.curNum)
end

function PVEBuildRecruitView:onAddClick()
    local sliderValue = self.m_slider:getValue() + 1
    sliderValue = math.min(self.leftMax,sliderValue)
    self.curSliderNum = sliderValue
    self.m_slider:setValue(sliderValue)
    self:refreshSlider(self.curNum)
end

function PVEBuildRecruitView:refreshSlider()
    if table.isNilOrEmpty( self.recruitmentOneUse) then
        return
    end
    local enoughCount = 0
    for i,v in ipairs( self.recruitmentOneUse) do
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
    local proStr = self.curSliderNum.."/"..self.leftMax
    self.ui.m_lbResourcePercent:setString( proStr)
    local isEnabled = enoughCount == #self.recruitmentOneUse and self.curSliderNum > 0
    self.ui.m_btnRecruit:setEnabled(isEnabled)
end

function PVEBuildRecruitView:onEnter()
   
end

function PVEBuildRecruitView:onExit()

end

function PVEBuildRecruitView:onClickRecruiment()
    local function callBack()
        local instance = PVEMapController:call("getInstance")
        instance:call("reqRecruitCommand", self.cityIndex, self.curSliderNum)
        gNotifierCenter:trigger("MSG_PVEBuildCommonView_closeSelf")
    end
    if  self.dstMarchSize and  self.dstMarchSize > 0 then
        PVEMapCtl:showMarchSecondConfim(self.dstMarchSize,callBack)
        return
    end
    callBack()

end

return PVEBuildRecruitView