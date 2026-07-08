local integrateMonetAppear = class("integrateMonetAppear", Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowAppear"))

function integrateMonetAppear:initSpine()
    self.json = "sk_monet_appear.json"
	self.atlas = "sk_monet_appear.atlas"
end

return integrateMonetAppear