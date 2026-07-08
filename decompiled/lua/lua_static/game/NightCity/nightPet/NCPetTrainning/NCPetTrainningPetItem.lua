--宠物训练 宠物cell

local NCPetTrainningPetItem = class("NCPetTrainningPetItem", cc.Node)
function NCPetTrainningPetItem:initCell()
  
end
function NCPetTrainningPetItem:create()
    local view = NCPetTrainningPetItem.new()
    CCBLoadFile('NCPetTrainningPetItem.ccbi', view)
    view:initCell()
    return view
end
function NCPetTrainningPetItem:refreshCell( info ,isSelect)
    local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')

    NCPetBaseInfo:setPetItemBg(self.m_cellBg, info.stage)
    local baseConfig = info.baseConfig
    self.m_lbNameLV:setString("Lv."..info.level..getLang(baseConfig.name))
    NCPetBaseInfo:setPetRarity( self.m_sprRarity,baseConfig.value)
   -- self.m_lblRarity:setString(baseConfig.value)
    
    local typeIcon = NCPetBaseInfo:getPetTypeIcon(baseConfig.pet_type)
    self.m_sprType:setSpriteFrame(CCLoadSprite:call("getSF", typeIcon))

    local sf = CCLoadSprite:call("getSF", baseConfig.icon..".png")
    self.m_sprPet:setSpriteFrame(sf)
    self:setSelect(isSelect)
    self.m_lbTrain:setString(getLang("52236992"))
    self.m_lbTrain:setVisible(info.train == "1")
end
function NCPetTrainningPetItem:setSelect(isVisible)
     self. m_sprSelect:setVisible(isVisible)
end
return NCPetTrainningPetItem
