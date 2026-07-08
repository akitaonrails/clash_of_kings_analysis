--魔宠图鉴 详情进度界面
local NCPetAtlasDetailView = class("NCPetAtlasDetailView", function( )
	  return PopupBaseView:create()
end)
local WIDTH = 408
function  NCPetAtlasDetailView:ctor()
      self.ctrl = require("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasCtl").getInstance()
end

function NCPetAtlasDetailView:create(id)
	local view = NCPetAtlasDetailView.new()
	Drequire("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasDetailView_ui"):create(view, 0)
   if view:initNode(id) then return view end
end

function NCPetAtlasDetailView:initNode( id)
    self:registerTouch()
	local info,config = self.ctrl:getFettersInfoConfigById(id)
    if not info then return end
    self.id = id
    self.ui.m_lbTitle:setString(getLang(config.name))
  
 
    self.curSelectPet = 0
	return true
end

function NCPetAtlasDetailView:refreshUI()
	local info,config = self.ctrl:getFettersInfoConfigById( self.id)
    if not info then return end
	local petIds =config.pet_id
    local scale =  #petIds > 3 and 0.9 or 1
    local TAP = 30/#petIds 
    self.petWidth = self.petWidth or 0
    for i,v in ipairs(petIds) do
        local data = {config = config,fettersInfo = info,petId = v,proCallBack= function ()
             self:popPetTaskTip(i,v)
             
             
        end}
       
        if not self["pet"..i] then
            self["pet"..i] = Drequire("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasPet"):create()
            self.ui.m_nodePet:addChild(self["pet"..i])
            self["pet"..i]:setAnchorPoint(0,0)
            local size =  self["pet"..i]:getContentSize()
            self["pet"..i]:setPositionX(self.petWidth)
           
            self["pet"..i]:setScale(scale)
            local tempTap = i == #petIds and 0 or TAP
            self.petWidth = self.petWidth + size.width* scale + tempTap
        end
        self["pet"..i]:refreshCell(data)
    end
    self.ui.m_nodePet:setPositionX( - self.petWidth/2)
  
    if not self.taskView then
        --任务
        local data = {size = self.ui.m_nodeTask:getContentSize(),type = PET_ATLAS_EFFECT_CELL.TASK,fettersId=  self.id}
        self.taskView = Drequire('game.NightCity.nightPet.NCPetAtlas.NCPetAtlasAttrNode'):create(data)
        self.ui.m_nodeTask:addChild(self.taskView)
    else
        self.taskView:refresh()
    end
  
--    self.ctrl.newEffect[self.id] = {}
--    self.ctrl.newEffect[self.id]["1"] = 1
    if not table.isNilOrEmpty(self.ctrl.newEffect[self.id]) then
        local newEffectTip = Drequire('game.NightCity.nightPet.NCPetAtlas.NCPetAtlasNewEffecfTip'):create(self.id)
        PopupViewController:addPopupView(newEffectTip)
    end
    
end

function NCPetAtlasDetailView:registerTouch( ... )
    -- body
       local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        end
     end
    
     self.ui.m_layerTipTouch:registerScriptTouchHandler(touchHandle)
     self.ui.m_layerTipTouch:setTouchEnabled(true)
     self.ui.m_layerTipTouch:setSwallowsTouches(true)
  
end

function NCPetAtlasDetailView:onTouchBegan( x,y )
    if self.ui.m_layerTipTouch:isVisible(true) and  touchInside( self.ui.m_layerTipTouch, x, y) then
        self.startTouchPt = cc.p(x, y)
        --关闭提示
        if  self["pet"..self.curSelectPet] then
            self["pet"..self.curSelectPet]:setProBtnSelect(false)
        end
        self.ui.m_nodeAttrTip:setVisible( false)
       
        return true
    end
    return false

end


--宠物任务提示
function NCPetAtlasDetailView:popPetTaskTip(index,petId)
 
    local isVisible = self.ui.m_nodeAttrTip:isVisible()
   
    if index == self.curSelectPet then
        if self["pet"..index] then
            self["pet"..index]:setProBtnSelect(not isVisible)
        end
        self.ui.m_nodeAttrTip:setVisible( not isVisible)
        return
    end
    local info,config = self.ctrl:getFettersInfoConfigById( self.id)
    local data = {size = self.ui.m_nodeAttr:getContentSize(),type = PET_ATLAS_EFFECT_CELL.PET,fettersId=  self.id,petId =  petId}
    if index ~= self.curSelectPet then
        self.ui.m_nodeAttr:removeAllChildren()
        local view = Drequire('game.NightCity.nightPet.NCPetAtlas.NCPetAtlasAttrNode'):create(data)
        self.ui.m_nodeAttr:addChild(view)
        self.ui.m_nodeAttrTip:setVisible( true)
    end
    if self["pet"..index] then
        self["pet"..index]:setProBtnSelect(true)
     end
    if self["pet".. self.curSelectPet] then
        self["pet".. self.curSelectPet]:setProBtnSelect(false)
    end
    self.curSelectPet = index
end


function NCPetAtlasDetailView:onClickClose( ... )
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	PopupViewController:call("removePopupView", self)
end


function NCPetAtlasDetailView:onEnter( )
    self:refreshUI()
	registerScriptObserver(self, self.refreshUI, "NCPetAtlas_refresh")
 

end



function NCPetAtlasDetailView:onExit( )
	unregisterScriptObserver(self, "NCPetAtlas_refresh")
	
end




return NCPetAtlasDetailView
