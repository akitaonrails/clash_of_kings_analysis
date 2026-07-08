
--魔宠图鉴

local NCPetAtlasCell = class("NCPetAtlasCell", function()
    return CCTableViewCell:new() 
end)
function NCPetAtlasCell:initCell()
  
    self.ctrl = require("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasCtl").getInstance()
    self.progressBar = cc.ProgressTimer:create(CCLoadSprite:createSprite("tujian_loading.png"))
    self.progressBar:setMidpoint(ccp(0.5,0.5))
    self.progressBar:setType(kCCProgressTimerTypeRadial)
    self.progressBar:setPercentage(0)
    self.progressBar:setRotation(-90)
    self.ui.m_nodeBar:addChild(self.progressBar)
end
function NCPetAtlasCell:create()
    local view = NCPetAtlasCell.new()
    
    Drequire("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasCell_ui"):create(view, 0)
    view:initCell()
    return view
end



function NCPetAtlasCell:refreshCell( id, idx )
    local info,config = self.ctrl:getFettersInfoConfigById(id)
    if not info then return end
    self.id = id
    --背景图
    local sf = CCLoadSprite:call("getSF", (config.ad_pic or "" )..".png")
    self.ui.m_sprBgPic:setSpriteFrame(sf)
    --进度
    local pro = self:getFettersPro(info)
    
    self.progressBar:setPercentage(pro)
    self.ui.m_lbPro:setString(math.floor(pro) .."%")
   
    self:setAni(pro >= 100)
    --名字
    self.ui.m_lbName:setString(getLang(config.name))
    -- 属性激活情况
    self.ui.m_nodeAttr:removeAllChildren()
    local data = {size = self.ui.m_nodeAttr:getContentSize(),type = PET_ATLAS_EFFECT_CELL.EFFECT, fettersId=  id}
    local attrNode = Drequire('game.NightCity.nightPet.NCPetAtlas.NCPetAtlasAttrNode'):create(data)
    self.ui.m_nodeAttr:addChild(attrNode)
    self.ui.m_nodeAttr:setZOrder(1000)
    --小红点
   self.ui.m_nodeRedP:setVisible(self.ctrl:getFettersActiviteRedp(id) > 0)
   
end
function NCPetAtlasCell:setAni(needVisible)
    --添加动画
    if self.ani then
       
        self.ani:setVisible(needVisible)
        return
    end
    if needVisible and not  self.ani  then
        self.ani = utils.createSpine( "NCPetAtlasSpine","animation")
      
        if  self.ani then
            self.ui.m_progressNode:addChild( self.ani)
           
        end
    end
end
function NCPetAtlasCell:getFettersPro(info)
    local list = info.effectStatus
    local len = 0
    local pro = 0
    for k,v in pairs(list) do
        if v.isActive == PET_ATLAS_STATUS.ACTIVITE then
            pro = pro + 1
        end
        len = len + 1
    end
   
    return pro/len *100
end


function NCPetAtlasCell:onEnter()
    
end

function NCPetAtlasCell:onExit()
   
end



return NCPetAtlasCell
