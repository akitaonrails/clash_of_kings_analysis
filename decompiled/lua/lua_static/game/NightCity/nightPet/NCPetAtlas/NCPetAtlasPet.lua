
--魔宠图鉴
local NCPetAtlasPet = class("NCPetAtlasPet", function()
    return CCTableViewCell:new() 
end)
function NCPetAtlasPet:initCell()
    
end
function NCPetAtlasPet:create()
    local view = NCPetAtlasPet.new()
    view.ctrl = require("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasCtl").getInstance()
    Drequire("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasPet_ui"):create(view, 0)
    view:initCell()
    return view
end

function NCPetAtlasPet:setParticle(isVisible)
    if not self.particle then
        for i = 0, 2 do
            local resName = string.format("QueueGlow_%d", i)
            self.particle = ParticleController:call("createParticle", resName)
            if self.particle then
                self.ui.m_nodePar:addChild(self.particle)
            end
        end
    end
    self.ui.m_nodePar:setVisible(isVisible)
  
end

function NCPetAtlasPet:refreshCell( info,idx )
    self.info = info
    --宠物图片
    
    local baseConfig =  NCPetController:getInstance():getConfigModel():getNightPetConfigById(info.petId)
    local pic = baseConfig.icon
    local sf = CCLoadSprite:call("getSF", pic..".png")
    self.ui.m_sprPet:setSpriteFrame(sf)
    local status = info.fettersInfo.petStatus[info.petId]
    --宠物未拥有时 是灰的
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprPet, status ~= PET_ATLAS_STATUS.ACTIVITE)   
    self:setParticle(status == PET_ATLAS_STATUS.NOT_ACTIVITE)
    self.ui.m_nodeActivite:setVisible(status == PET_ATLAS_STATUS.NOT_ACTIVITE)
    self.ui.m_btnActivate:setEnabled(status ==  PET_ATLAS_STATUS.NOT_ACTIVITE)
    self.ui.m_petPro:setVisible(status == PET_ATLAS_STATUS.ACTIVITE)
    self.ui.m_lbName:setVisible(status ==  PET_ATLAS_STATUS.NOT_HAVE)
    
    local petName = baseConfig.name
    self.ui.m_lbName:setString(getLang(petName))
    
end

function NCPetAtlasPet:onClickBtnPro()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    --展示进度
    if  self.info.proCallBack then
        self.info.proCallBack()
    end
end
--进度按钮选中
function NCPetAtlasPet:setProBtnSelect(isSelect)
    self.ui.m_sprProSelect:setVisible(isSelect)
end
--点击激活
function NCPetAtlasPet:onClickBtnActivate()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_btnActivate:setEnabled(false)
    self.ctrl:reqActivite( self.info.petId)
end
function NCPetAtlasPet:onEnter()
    
end

function NCPetAtlasPet:onExit()
   
end



return NCPetAtlasPet
