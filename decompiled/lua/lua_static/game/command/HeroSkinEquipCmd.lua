local HeroSkinEquipCmd = class("HeroSkinEquipCmd", LuaCommandBase)

function HeroSkinEquipCmd.create(heroId, skinId)
  local ret = HeroSkinEquipCmd.new()
  ret:initWithName("heroSkin.equip")
  ret:putParam("heroId", CCInteger:create(atoi(heroId)))
  ret:putParam("skinId", CCString:create(skinId))
  ret.heroId = heroId
  ret.skinId = skinId
  return ret
end

function HeroSkinEquipCmd:handleReceive( dict )
	MyPrint("HeroSkinEquipCmd:handleReceive")
	local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        if tbl == true then
            CCSafeNotificationCenter:postNotification("HeroSkinView:removeWaitInterface") 
        end
		return tbl
    end
    dump(tbl, "HeroSkinEquipCmd:handleReceive")
    local data = {
        heroId = self.heroId,
        skinId = self.skinId,
        skins = tbl
    }
    require("game.hero.HeroSkinManager").getInstance():equipSkinDone(data)
    local officeId = HeroManager.getHeroOfficeId(self.heroId)
    if officeId == "53830" or officeId == "53833" then
        CCSafeNotificationCenter:postNotification("UpdateGarrisonHeroState")
    end
	return true
end

return HeroSkinEquipCmd