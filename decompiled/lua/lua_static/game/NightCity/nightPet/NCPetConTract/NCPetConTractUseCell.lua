--宠物合成资源消耗cell


local NCPetConTractUseCell = class("NCPetConTractUseCell", function()
    return CCTableViewCell:new() 
end)
function NCPetConTractUseCell:initCell()
    self.ctrl = NCPetTranningCtl.getInstance()
end
function NCPetConTractUseCell:create()
    local view = NCPetConTractUseCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCPetConTractUseCell.ccbi",0,nil,true, {})
    view:initCell()
    return view
end
function NCPetConTractUseCell:initCell( ... )
    self.ctrl = require("game.NightCity.nightPet.NCPetConTract.NCPetConTractCtl").getInstance()
end
function NCPetConTractUseCell:refreshCell( info, idx )
  
    self.ui.m_nodeItem:removeAllChildren()
    local itemData = {type = 0,itemId = info.itemId}
    LibaoCommonFunc.createItemInfoShow(itemData,  self.ui.m_nodeItem, 50, nil, nil, nil, true) 
    self.ui.m_nodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self.ui.m_lbNum:setString(CC_ITOA_2K(info.need * info.copyNum))

    local color =  self.ctrl:isRCEnough(info.itemId,info.need * info.copyNum) and ccc3(188,188,188) or ccc3(255,0,0)
    self.ui.m_lbNum:setColor(color)
end

function  NCPetConTractUseCell:onEnter()
    
end
function NCPetConTractUseCell:onExit()
  
end

return NCPetConTractUseCell                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                
