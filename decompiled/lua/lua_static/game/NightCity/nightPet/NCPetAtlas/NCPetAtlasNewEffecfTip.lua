--魔宠图鉴
local NCPetAtlasNewEffecfTip = class("NCPetAtlasNewEffecfTip", function( )
	  return PopupBaseView:create()
end)

function  NCPetAtlasNewEffecfTip:ctor()
   self.ctrl = require("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasCtl").getInstance()
end

function NCPetAtlasNewEffecfTip:create(fettersId)
	local view = NCPetAtlasNewEffecfTip.new()
	
	Drequire("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasNewEffecfTip_ui"):create(view, 1)
    if view:initNode(fettersId) then return view end
end

function NCPetAtlasNewEffecfTip:initNode( fettersId)
	self:createTip(fettersId)
    return true
end


function NCPetAtlasNewEffecfTip:createTip(fettersId)
 
    local info,config = self.ctrl:getFettersInfoConfigById(fettersId)
    if not info then return end
 
    local height = 0
     for i,v in ipairs(config.effects) do
        if self.ctrl.newEffect[fettersId][v.effect_level] then
            local effectDesc =  self.ctrl:getEffectDesc(v)
            for i,descInfo in ipairs(effectDesc) do
                local  effectLB = cc.Label:createWithSystemFont(descInfo.desc.."  "..getLang("52237443"), "Helvetica", 18)
                effectLB:setAnchorPoint(ccp(0.5,1))
                effectLB:setColor(ccc3(214,211,165))
                
                self.ui.m_nodeUpTip:addChild(effectLB)
                effectLB:setPositionY(-height)
                height = height + effectLB:getContentSize().height
            end
        end
     end
     self.ctrl.newEffect[fettersId] = {}

     local textFomat1 = "<s 18><c 00ff00ff>"
     local textFomat2 = "<c ffffffff>"
     local text =textFomat1..getLang("52237441",getLang(config.name)..textFomat2)
     local  tempLB = cc.Label:createWithSystemFont(getLang("52237441",getLang(config.name)), "Helvetica", 18)
     local tempWidth = tempLB:getContentSize().width > 400 and 400 or tempLB:getContentSize().width +1
     local fettersLB = IFHyperlinkText:call("create",text,cc.size(tempWidth,0), false, false)
     fettersLB:setAnchorPoint(ccp(0.5,1))
     self.ui.m_nodeUpTip:addChild(fettersLB)
     fettersLB:setPositionY(-height-20)
 end

function NCPetAtlasNewEffecfTip:onEnter( )
	
	
end
function NCPetAtlasNewEffecfTip:onExit( )
   
end


function NCPetAtlasNewEffecfTip:onClickClose()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	PopupViewController:call("removePopupView", self)
end
return NCPetAtlasNewEffecfTip