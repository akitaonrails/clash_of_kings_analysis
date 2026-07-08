--pve建筑捐献界面
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()

--pve 主ui
local PVEDonate = class("PVEDonate", function()
    return PopupBaseView:create()
end)

function PVEDonate:ctor(cityIndex)
    self.cityIndex = cityIndex
end

function PVEDonate:create(cityIndex)
    local view = PVEDonate.new(cityIndex)
    Drequire("game.PVE2023.PVEDonate_ui"):create(view)
    if view:initNode() then
        return view
    end
end

function PVEDonate:initNode()
    registerTouchHandler(self)
    self:createDonationSlider()

    PVEMapCtl:reqPointDetail( self.cityIndex)
    return true
end

function PVEDonate:createDonationSlider()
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

function PVEDonate:refreshUI(tbl)
    local buildInfo = tbl.buildInfo
    self.donateInfo =  tbl.buildInfo.donateInfo
    local config = PVEMapCtl:getPVEConfig():getCarrierConfig(buildInfo.buildId)
    if not config then
        return 
    end
  
    --建筑图标
    self.ui.m_nodeBuild:removeAllChildren()
    local posunstr = buildInfo.buildState ==  PVEMapConst.BUILD_STATE.DONATE and "_posun" or ""
    local pic = CCLoadSprite:createSprite(config.icon..posunstr..".png")
    CCCommonUtilsForLua:call('setSpriteMaxSize',  pic, 220, true)
    self.ui.m_nodeBuild:addChild(pic)
    --描述
    local desc = getLang("52630521",config.level).."\n"
                 ..getLang("52630523",self:getFinishPro()).."\n"..getLang(config.desc)
    self.ui.m_lbDes:setString(desc)
    --建筑名称
    self.ui.m_lbName:setString(getLang(config.name))
    self.ui.m_lbSpe:setString(getLang("52630524",config.build_max_rate.."%"))
    self.maxRate = tonumber(config.build_max_rate)
    self.m_slider:setMaximumValue(self.maxRate*10)
    --坐标
    local instance =  PVEMapController:call("getInstance")
    local point = instance:call("getTilePtByIndex",self.cityIndex)
    self.ui.m_lbCoordinate:setString(string.format("(%d,%d)", point.x, point.y))

 
    self.ui.m_lbTili:setString("x1")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDonation, getLang("52630526"))
    --捐献道具
    for i=1,4 do
        local info = buildInfo.donateInfo[i]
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
   self.dstMarchSize = tonumber(tbl.dstMarchSize or 0)
   
end
function PVEDonate:getFinishPro()
   local oneitem =  self.donateInfo[1]
   local pro = math.floor(oneitem.nowNum*1000/oneitem.totalNum) 
   return pro/10 .. "%"
end
function PVEDonate:refreshSlider()
    if table.isNilOrEmpty(self.donateInfo) then
        return
    end
    local enoughCount = 0
    for i,v in ipairs( self.donateInfo) do
        local count = self:getCurPro() * tonumber(v.totalNum)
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

function PVEDonate:getCurPro()
   
     return self.curSliderNum/1000
end
function PVEDonate:onClickDonation()
    local function callBack()
        local instance = PVEMapController:call("getInstance")
        local permille = self.curSliderNum
        PVEMapCtl.buildDonatePro = self:getCurPro()
        instance:call("reqDonateCommand", self.cityIndex, permille)
        self:call("closeSelf")
    end
    if  self.dstMarchSize and  self.dstMarchSize > 0 then
        PVEMapCtl:showMarchSecondConfim(self.dstMarchSize,callBack)
        return
    end
    callBack()
end
function PVEDonate:onSubClick()
   
    local sliderValue = self.m_slider:getValue() - 1
    sliderValue = math.max(0,sliderValue)
    self.curSliderNum = sliderValue
    self.m_slider:setValue(sliderValue)
    self:refreshSlider()
end

function PVEDonate:onAddClick()
    local sliderValue = self.m_slider:getValue() + 1
    sliderValue = math.min(self.maxRate*10,sliderValue)
    self.curSliderNum = sliderValue
    self.m_slider:setValue(sliderValue)
    self:refreshSlider(self.curNum)
end
function PVEDonate:onTouchBegan(x, y)
    if not touchInside(self.ui.m_bg, x, y) then
        return true
    end

    return false
end

function PVEDonate:onTouchMoved(x, y)

end

function PVEDonate:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        self:call("closeSelf")
    end
end
function PVEDonate:onEnter()
    gNotifierCenter:listen("MSG_PVE_WORLD_GET_DETAIL", self.refreshUI, self)
end

function PVEDonate:onExit()
    gNotifierCenter:ignore("MSG_PVE_WORLD_GET_DETAIL", self.refreshUI, self)
end


return PVEDonate
