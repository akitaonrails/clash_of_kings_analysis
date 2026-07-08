--pve招募界面
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()

--pve 主ui
local PVERecruitmentCenter = class("PVERecruitmentCenter", function()
    return PopupBaseView:create()
end)

function PVERecruitmentCenter:ctor(cityIndex)
    --save the params
    self.cityIndex = cityIndex
end

function PVERecruitmentCenter:create(cityIndex)
    local view = PVERecruitmentCenter.new(cityIndex)
    Drequire("game.PVE2023.PVERecruitmentCenter_ui"):create(view)
    if view:initNode() then
        return view
    end
end
function PVERecruitmentCenter:initNode()
    registerTouchHandler(self)
    self:createDonationSlider()
    PVEMapCtl:reqPointDetail( self.cityIndex)
    return true
end
function PVERecruitmentCenter:refreshNode(tbl)
    self.dstMarchSize = tonumber(tbl.dstMarchSize or 0)
    local buildInfo = tbl.buildInfo
    local remainInfo =  tbl.buildInfo.remainInfo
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
                 ..getLang("52630542",remainInfo.remainArmy,config.para1,config.para2)
                 .."\n"..getLang(config.desc)
    self.ui.m_lbDes:setString(desc)
    --建筑名称
    self.ui.m_lbName:setString(getLang(config.name))
   
  
    --坐标
    local instance =  PVEMapController:call("getInstance")
    local point = instance:call("getTilePtByIndex",self.cityIndex)
    self.ui.m_lbCoordinate:setString(string.format("(%d,%d)", point.x, point.y))

    self.ui.m_lbTili:setString("x1")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("52630457"))

   
    local left = PVEDataCtl:getMaxToops() - PVEDataCtl:getCurToops() - PVEDataCtl:getHurtToops()
    self.m_slider:setMaximumValue(left)
    self.ui.m_lbSpe:setString(getLang("52630543",left))
    self.leftMax  = left
    --资源
    local recruitmentOneUse = string.splitNSep(config.para3,"|;")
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


  

function PVERecruitmentCenter:createDonationSlider()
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
function PVERecruitmentCenter:onSubClick()
    local sliderValue = self.m_slider:getValue() - 1
    sliderValue = math.max(0,sliderValue)
    self.curSliderNum = sliderValue
    self.m_slider:setValue(sliderValue)
    self:refreshSlider(self.curNum)
end

function PVERecruitmentCenter:onAddClick()
    local sliderValue = self.m_slider:getValue() + 1
    sliderValue = math.min(self.leftMax,sliderValue)
    self.curSliderNum = sliderValue
    self.m_slider:setValue(sliderValue)
    self:refreshSlider(self.curNum)
end

function PVERecruitmentCenter:refreshSlider()
    if table.isNilOrEmpty( self.recruitmentOneUse) then
        return
    end
    local enoughCount = 0
    for i,v in ipairs( self.recruitmentOneUse) do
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
    local proStr = self.curSliderNum.."/"..self.leftMax
    self.ui.m_lbResourcePercent:setString( proStr)
    local isEnabled = enoughCount == #self.recruitmentOneUse and self.curSliderNum > 0
    self.ui.m_btn:setEnabled(isEnabled)
end
function PVERecruitmentCenter:onEnter()
   
    gNotifierCenter:listen("MSG_PVE_WORLD_GET_DETAIL", self.refreshNode, self)
end

function PVERecruitmentCenter:onExit()
   
    gNotifierCenter:ignore("MSG_PVE_WORLD_GET_DETAIL", self.refreshNode, self)
end

function PVERecruitmentCenter:onClickRecruiment()
    local function callBack()
        local instance = PVEMapController:call("getInstance")
        instance:call("reqRecruitCommand", self.cityIndex, self.curSliderNum)
        self:call("closeSelf")
    end
    if  self.dstMarchSize and  self.dstMarchSize > 0 then
        PVEMapCtl:showMarchSecondConfim(self.dstMarchSize,callBack)
        return
    end
    callBack()

end
function PVERecruitmentCenter:onTouchBegan(x, y)
    if not touchInside(self.ui.m_bg, x, y) then
        return true
    end
    return false
end
function PVERecruitmentCenter:onTouchMoved(x, y)

end

function PVERecruitmentCenter:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        self:call("closeSelf")
    end
end

return PVERecruitmentCenter