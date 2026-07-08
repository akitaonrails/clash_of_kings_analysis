local SBFMDartsDetailView = class("SBFMDartsDetailView", PopupBaseView)
local SBFMDartsDetailCell = class("SBFMDartsDetailCell", function()
    return  cc.Node:create()
end)

function SBFMDartsDetailView:create(ownerInfo, camelUuid, uuid, rewardT, baseRate,isDarts)
    local view = SBFMDartsDetailView.new(ownerInfo, camelUuid, uuid, rewardT, baseRate,isDarts)
    Drequire("game.SkyBattlefield.SBFMineEscort.ui.SBFMDartsDetailView_ui"):create(view, 1)
    if view:initView() then return view end
end

function SBFMDartsDetailView:ctor(ownerInfo, camelUuid, uuid, rewardT, baseRate,isDarts)
    self.ownerInfo = ownerInfo
    self.camelUuid = camelUuid
    self.uuid = uuid
    self.rewardT = rewardT
    self.baseRate = baseRate
    self.isDarts = isDarts
    self.armyCells = {}
    self.totalTroops = 0
    self.escortHeroSwitch = CCCommonUtilsForLua:isFunOpenByKey("big_escort")
    self.ctrl = SBFMController.getInstance()
end

function SBFMDartsDetailView:initView()
    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2)
    end
    


    if self.uuid == "" then
        self.ui.m_allNumLabel:setString("0")
    else
       
      self.ctrl:ViewCaravanTroop(self.uuid)
    end


    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    registerTouchHandler(self)

    return true
end




function SBFMDartsDetailView:refreshCaravanView(params)
     
    local data = dictToLuaTable(params)
    
    self.totalH = 20

    self.scrollView = CCScrollView:create(self.ui.m_aListNode:getContentSize())
    self.scrollView:setDirection(kCCScrollViewDirectionVertical)
    self.scrollView:setPosition(cc.p(0,0))
    self.ui.m_aListNode:addChild(self.scrollView)
   
    local listWeight = self.ui.m_aListNode:getContentSize().width


    for k ,v in ipairs(data.marches or {}) do 
      
        local view =  SBFMDartsDetailCell:create(v,self.ownerInfo)
      
         view:setPosition(ccp(0,self.totalH))
        self.totalH = self.totalH + view:getHeight() + 20
        
        self.scrollView:addChild(view)
    end 

    self.scrollView:setContentSize(cc.size(self.ui.m_aListNode:getContentSize().width,self.totalH));
    self.scrollView:setContentOffset(ccp(0, self.ui.m_aListNode:getContentSize().height - self.totalH));
    
    Dprint("adada")
end 





function SBFMDartsDetailView:onEnterFrame()

end
function SBFMDartsDetailView:cancel(tbl)
    self:call("closeSelf")
end


function SBFMDartsDetailView:onEnter()

    registerScriptObserver(self, self.refreshCaravanView, "COMMERCIAL_CARAVAN_TROOPVIEW")
    gNotifierCenter:listen("darts_troop_cancel", self.cancel, self)
end

function SBFMDartsDetailView:onExit()
    unregisterScriptObserver(self, "COMMERCIAL_CARAVAN_TROOPVIEW")
    gNotifierCenter:ignore("darts_troop_cancel", self.cancel, self)
end

function SBFMDartsDetailView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function SBFMDartsDetailView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    self:call("closeSelf")
end


function SBFMDartsDetailCell:create(info,marchOnwer)
	local view = SBFMDartsDetailCell.new()
    if  view:initView(info,marchOnwer) then  return view end
	return view
end

function SBFMDartsDetailCell:getHeight()
     
    return self.totalH 
end 

function SBFMDartsDetailCell:initView(data,marchOnwer)
    
    self:setContentSize(cc.size())
    self.totalH  = 30 
    
    self.data = data
    self.marchOnwer = marchOnwer
    self.width = 576
    local infoNode = cc.Node:create()
    
    self:addChild(infoNode)
    
    local img = CCLoadSprite:call("createScale9Sprite", "BG_danse06.png")
    img:setContentSize(cc.size(self.width, 40))
    infoNode:addChild(img)
    
    local  m_ownerText = cc.LabelTTF:create(data.ownerInfo.name, "Helvetica", 16)
  
    local  totalTroops = cc.LabelTTF:create(data.totalTroops, "Helvetica", 16)
    local  m_allLabel = cc.LabelTTF:create(getLang("114333"), "Helvetica", 16)
    

    m_ownerText:setAnchorPoint(ccp(0,0.5))
    totalTroops:setAnchorPoint(ccp(0,0.5))
    m_allLabel:setAnchorPoint(ccp(0,0.5))
     


    infoNode:addChild(m_ownerText)
    infoNode:addChild(totalTroops)
    infoNode:addChild(m_allLabel)
    
    m_ownerText:setPosition(ccp(-265.0,0))
    m_allLabel:setPosition(ccp(-90,0))
 
    local size = m_allLabel:getContentSize()
    local x = m_allLabel:getPositionX()
    totalTroops:setPositionX(size.width + x + 8)
    
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")

    if myUid  == marchOnwer.uid then 
        local m_cancelBtn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'panel_close_btn.png'))
      --  CCCommonUtilsForLua:call('setButtonTitle', m_cancelBtn, _lang('115157'))
        m_cancelBtn:addHandleOfControlEvent(function(...) self:onCancelBtnClick() end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        m_cancelBtn:setPreferredSize(cc.size(50,50))
        m_cancelBtn:setAnchorPoint(ccp(0.5,0.5))
        m_cancelBtn:setScale(0.8)
        m_cancelBtn:setPosition(ccp(270, 0))
        infoNode:addChild(m_cancelBtn)
    end 
    if data.soldiers then
        local height = 0
        local count = #data.soldiers
        for index = 1, count do
            local v = data.soldiers[index]
            local cell = Drequire("game.CivFortress.Barrack.CampDetailArmyCell"):create()
          

            height = cell:getContentSize().height
            local x = 0
            if index % 2 == 0 then
                x = cell:getContentSize().width
            end
            local y =  math.floor((index -1) / 2)
            y = y * height

            cell:setPosition(cc.p(x,y))
            cell:setData(v.armyId .. ";" .. v.count)
            cell:setStar(v.star)
            cell:setMult(data.mult)
            
            self:addChild(cell)
            --table.insert(self.armyCells, cell)
        end
        self.totalH = self.totalH + (math.floor(count / 2) + count % 2) * height
    end

 
    
    -- local titleBar = Drequire("game.CivFortress.Barrack.CampDetailTitleCell"):create()
    -- titleBar:setTitle(getLang("108585"))
    -- self:addChild(titleBar)
    -- titleBar:setPosition(cc.p(0,self.totalH))
    -- self.totalH = self.totalH + titleBar:getContentSize().height

    local width = 0
    local height = 0
    if data.newGeneral then
        -- hero
        local hero = Drequire("game.CivFortress.Barrack.CampDetailHeroCell"):create()
        self:addChild(hero)
        width = hero:getContentSize().width
        height = hero:getContentSize().height
        hero:setPosition(cc.p(11, self.totalH))
        self.totalH = self.totalH + hero:getContentSize().height
        hero:setData(data.newGeneral.generalId, data.newGeneral.level)
    end

    if data.petDragon then
        local dragon = Drequire("game.CivFortress.Barrack.CampDetailDragonCell"):create()
        self:addChild(dragon)
        local width1 = dragon:getContentSize().width
        dragon:setPosition(cc.p(11 + width , self.totalH - height))
        if height == 0 then
            self.totalH = self.totalH + dragon:getContentSize().height
        end
        dragon:setData(data.petDragon.itemId)
    end
     
    self.totalH = self.totalH  + 30
    infoNode:setPosition(ccp(self.width/2,self.totalH))

end 

function SBFMDartsDetailCell:onCancelBtnClick()
    Dprint("")
    -- 攻城车不能遣返
    if self.data.teamType == "4" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("165095"))
        return
    end
    local ctl = require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
    
    if self.data.teamId ~= "" then 
        ctl:reqSkyReturn(self.data.uuid,self.data.teamId,true)
    else 
        ctl:reqSkyReturn(self.data.uuid,nil,true)
    end 
  
end 
return SBFMDartsDetailView