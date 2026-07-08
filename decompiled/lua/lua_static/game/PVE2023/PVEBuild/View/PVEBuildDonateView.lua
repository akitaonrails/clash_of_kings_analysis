--pve捐献模块
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()

local PVEBuildDonateView = class("PVEBuildDonateView", function()
    return cc.Node:create()
end)

function PVEBuildDonateView:create(params)
    local view = PVEBuildDonateView.new()
    Drequire("game.PVE2023.PVEBuild.View.PVEBuildDonateView_ui"):create(view)
    if view:initNode(params) then
        return view
    end
end

function PVEBuildDonateView:initNode(params)
    self.parent = params.parent
    self.model = params.model
    self.cityIndex = params.cityIndex
    self.buildData = self.model.buildData
    self.buildConfig = self.model.buildConfig
    self.moduleConfig = self.model.moduleConfig
    self.allData = self.model.allData
    self.viewBtnNames = self.model:getViewBtnNames(self.buildModuleId)
    self:createDonationSlider()
    self:refreshUI(self.buildData)
    return true
end

function PVEBuildDonateView:createDonationSlider()
    local sliderW = 500
    local sliderBg = CCLoadSprite:call("createScale9Sprite", "PVE_progress_04.png")
     sliderBg:setContentSize(CCSize(sliderW, 28))

    local proSp = CCLoadSprite:call("createSprite", "PVE_progress_02.png")
    local thuSp = CCLoadSprite:call("createSprite", "PVE_progress_01.png")

    self.m_slider = CCSliderBar:call("createSlider", sliderBg, proSp, thuSp)
    self.m_slider:setMinimumValue(0)
    self.m_slider:setMaximumValue(100)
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

function PVEBuildDonateView:refreshUI(tbl)
    self.donateInfo =  tbl.donateInfo
    if not self.buildConfig 
    or not self.donateInfo then
        return 
    end

    self.maxRate  = atoi(self.moduleConfig.unit_limit)
    self.ui.m_lbSpe:setString(getLang("52630524", self.maxRate.."%"))
    self.m_slider:setMaximumValue(self.maxRate*10)

     --描述
    local levelStr = self.buildConfig.level and (getLang("52630521",self.buildConfig.level).."\n") or ""
    local desc = levelStr
     ..getLang("52630523",self:getFinishPro()).."\n"..getLang(self.buildConfig.desc)
    self.parent.ui.m_lbDes:setString(desc)

    self.ui.m_lbTili:setString("x1")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDonation, getLang(self.viewBtnNames[1]))
    --捐献道具
    for i=1,4 do
        local info = tbl.donateInfo[i]
        self.ui["m_res"..i]:setVisible(info ~= nil)
        if info then
           local itemData = {
               type = 0,
               itemId = info.itemId,
               num = 0,
           }
           LibaoCommonFunc.createItemInfoShow(itemData, self.ui["m_nodeItem"..i], 40, nil, nil, nil, true)
           local count = 0
           self.ui["m_lbRes"..i]:setString( count.."/"..getToolCount(info.itemId))
       end
   end
   self:refreshSlider()
   self.dstMarchSize = atoi(self.allData.dstMarchSize)
end

function PVEBuildDonateView:getFinishPro()
   local oneitem =  self.donateInfo[1]
   local pro = math.floor(oneitem.nowNum*1000/(oneitem.totalNum)) 
   return pro/10 .. "%"
end

function PVEBuildDonateView:refreshSlider()
    if table.isNilOrEmpty(self.donateInfo) then
        return
    end
    local enoughCount = 0
    for i,v in ipairs( self.donateInfo) do
        local count = math.ceil(self:getCurPro() * tonumber(v.totalNum))
        local haveCount = getToolCount(v.itemId)
        self.ui["m_lbRes"..i]:setString( count.."/"..haveCount)
        local isEnough =  haveCount >= count
        self.ui["m_lbRes"..i]:setColor(not isEnough and ccc3(255,0,0) or ccc3(170,168,168))
        if isEnough then
            enoughCount = enoughCount + 1
        end
    end
    local proStr = table.concat({ self:getCurPro()*100,"%/",self.maxRate,"%"})
    self.ui.m_lbResourcePercent:setString( proStr)
    local isEnabled = enoughCount == #self.donateInfo and self.curSliderNum > 0
    self.ui.m_btnDonation:setEnabled(isEnabled)
end

function PVEBuildDonateView:getCurPro()
     return self.curSliderNum/1000
end

function PVEBuildDonateView:onClickDonation()
    local function callBack()
        local instance = PVEMapController:call("getInstance")
        local permille = self.curSliderNum
        PVEMapCtl.buildDonatePro = self:getCurPro()
        instance:call("reqDonateCommand", self.cityIndex, permille)
        gNotifierCenter:trigger("MSG_PVEBuildCommonView_closeSelf")
    end
    if  self.dstMarchSize and  self.dstMarchSize > 0 then
        PVEMapCtl:showMarchSecondConfim(self.dstMarchSize,callBack)
        return
    end
    callBack()
end

function PVEBuildDonateView:onSubClick()   
    local sliderValue = self.m_slider:getValue() - 1
    sliderValue = math.max(0,sliderValue)
    self.curSliderNum = sliderValue
    self.m_slider:setValue(sliderValue)
    self:refreshSlider()
end

function PVEBuildDonateView:onAddClick()
    local sliderValue = self.m_slider:getValue() + 1
    sliderValue = math.min(self.maxRate*10,sliderValue)
    self.curSliderNum = sliderValue
    self.m_slider:setValue(sliderValue)
    self:refreshSlider()
end

function PVEBuildDonateView:onEnter()
    
end

function PVEBuildDonateView:onExit()
    
end

return PVEBuildDonateView
