
--礼包图本地化相关数据:
--先使用param8中的数据，没找到，则使用通过国家获取的数据
local LibaoLocalizationController = class("LibaoLocalizationController")

local EXT_PNG = ".png"
function LibaoLocalizationController:ctor()
	self:resetAllParam()
end

function LibaoLocalizationController:resetAllParam(  )
	--通过国家设置的参数
	self.mainBg = ""
	self.btnBg = ""
	self.cellBg = ""
	self.numBg = ""
	self.cellTxtClr = ""
	self.numClr = ""
	self.midLabelPic = ""
	self.midLabelTxtClr = ""

	--通过param8设置的背景参数
	self.bgSetingTbl={}
end

function LibaoLocalizationController:initConfigData(dict)
	dump("LibaoLocalizationController:initConfigData+++")
	if not dict then 
		dump("error,dict is empty+++")
		return 
	end
	local params = dict:objectForKey("packageBackground")
    if params then
        local data = dictToLuaTable(params)
        self.mainBg = data.background
		self.btnBg = data.button
		self.cellBg = data.cell
		self.numBg = data.num
		self.numClr = data.num_colour
		self.cellTxtClr = data.text_colour
		self.midLabelPic = data.mid_pic
		self.midLabelTxtClr = data.mid_txt_clr
		-- dump(data,"packageBackground counrty data+++")
    end
end

function LibaoLocalizationController:isFuntionOpen(  )
	local open = CCCommonUtilsForLua:isFunOpenByKey("package_background")
	return open
end

--解析param8中的参数
function LibaoLocalizationController:parseBgSetting( libaoId, bgSeting )
	-- dump("LibaoLocalizationController:parseBgSetting+++")
	if bgSeting == nil or bgSeting == "" or libaoId == nil then
		-- dump("params empty+++")
		return
	end
	-- dump(bgSeting,"parseBgSettings+++"..libaoId)
	-- bgSeting = "c513_lbv4_morentu;btn.png;num.png;cell.png;255,0,0;0,255,0;mid_pic;mid_txt_clr; --8个
				--bottomParticleName;bottomParticlePos" --2个
	local tbl = string.split(bgSeting,";")
	if #tbl >= 6 then 
		self.bgSetingTbl[libaoId]={tbl[1],tbl[2],tbl[3],tbl[4],tbl[5],tbl[6],tbl[7],tbl[8],
									tbl[9],tbl[10]}
		-- dump(self.bgSetingTbl,"data+++")
	end
end

--x,y|x1,y1
function LibaoLocalizationController:getBottomParticlePos(libaoId)
	if self.bgSetingTbl[libaoId] and self.bgSetingTbl[libaoId][10] and self.bgSetingTbl[libaoId][10] ~="" then
		local tbl = string.split(self.bgSetingTbl[libaoId][10], "|")
		if #tbl >= 1 then 
			return tbl
		end
	end
	return nil
end

--par1|par2
function LibaoLocalizationController:getBottomParticleName(libaoId)
	if self.bgSetingTbl[libaoId] and self.bgSetingTbl[libaoId][9] and self.bgSetingTbl[libaoId][9] ~="" then 
		local tbl = string.split(self.bgSetingTbl[libaoId][9], "|")
		if tbl and #tbl >= 1 then
			return tbl
		end
	end
	return nil
end

function LibaoLocalizationController:isPicExisted( picName )
	local frame = CCLoadSprite:call("getSF", picName)
    if not frame then 
        dump(picName,"error:icon is not found+++")
        return false
    end
    return true
end

function LibaoLocalizationController:getMainBg(libaoId)
	-- dump(libaoId, "LibaoLocalizationController:getMainBg+++")
	if not libaoId or libaoId == "" then 
		return nil 
	end
	if self.bgSetingTbl[libaoId] then 
		local mainBg = self.bgSetingTbl[libaoId][1]
		if mainBg and mainBg ~= "" and self:isPicExisted(mainBg..EXT_PNG) then 
			return mainBg..EXT_PNG
		end
	end
	if self.mainBg and self.mainBg ~= "" and self:isPicExisted(self.mainBg..EXT_PNG) then 
		return self.mainBg..EXT_PNG
	end
	return nil
end

function LibaoLocalizationController:getBtnBg( libaoId )
	if not libaoId or libaoId == "" then 
		return nil 
	end
	if self.bgSetingTbl[libaoId] then 
		local btnBg = self.bgSetingTbl[libaoId][2]
		if btnBg and btnBg ~= "" and self:isPicExisted(btnBg..EXT_PNG) then 
			return btnBg..EXT_PNG
		end
	end
	if self.btnBg and self.btnBg ~= "" and self:isPicExisted(self.btnBg..EXT_PNG) then 
		return self.btnBg..EXT_PNG
	end
	return nil
end

function LibaoLocalizationController:getNumBg(libaoId)
	if not libaoId or libaoId == "" then 
		return nil 
	end
	if self.bgSetingTbl[libaoId] then 
		local numBg = self.bgSetingTbl[libaoId][3]
		if numBg and numBg ~= "" and self:isPicExisted(numBg..EXT_PNG) then 
			return numBg..EXT_PNG
		end
	end
	if self.numBg and self.numBg ~= "" and self:isPicExisted(self.numBg..EXT_PNG) then 
		return self.numBg..EXT_PNG
	end
	return nil
end

--中间图
function LibaoLocalizationController:getMidPic(libaoId)
	if not libaoId or libaoId == "" then 
		return nil 
	end
	if self.bgSetingTbl[libaoId] then 
		local midLabelPic = self.bgSetingTbl[libaoId][7]
		if midLabelPic and midLabelPic ~= "" and self:isPicExisted(midLabelPic..EXT_PNG) then 
			return midLabelPic..EXT_PNG
		end
	end
	if self.midLabelPic and self.midLabelPic ~= "" and self:isPicExisted(self.midLabelPic..EXT_PNG) then
		return self.midLabelPic..EXT_PNG
	end
	return nil
end

--中间文字颜色
function LibaoLocalizationController:getMidTxtClr(libaoId)
	-- dump(libaoId, "LibaoLocalizationController:getMidTxtClr+++")
	if not libaoId or libaoId == "" then 
		return nil 
	end
	-- dump(self.bgSetingTbl[libaoId],"data+++")
	if self.bgSetingTbl[libaoId] then 
		local midLabelTxtClr = self.bgSetingTbl[libaoId][8]
		if midLabelTxtClr and midLabelTxtClr ~= "" then 
			local tbl = string.split(midLabelTxtClr, ",")
			if #tbl >= 3 then 
				return tbl[1],tbl[2],tbl[3]
			end
		end
	end
	if self.midLabelTxtClr and self.midLabelTxtClr ~= "" then
		local tbl = string.split(self.midLabelTxtClr, ",")
		if #tbl >= 3 then 
			return tbl[1],tbl[2],tbl[3]
		end
	end
	return nil
end

function LibaoLocalizationController:getCellBg(libaoId)
	if not libaoId or libaoId == "" then 
		return nil 
	end
	if self.bgSetingTbl[libaoId] then 
		local cellBg = self.bgSetingTbl[libaoId][4]
		if cellBg and cellBg ~= "" and self:isPicExisted(cellBg..EXT_PNG) then 
			return cellBg..EXT_PNG
		end
	end
	if self.cellBg and self.cellBg ~= "" and self:isPicExisted(self.cellBg..EXT_PNG) then
		return self.cellBg..EXT_PNG
	end
	return nil
end

function LibaoLocalizationController:getTxtClr(libaoId)
	-- dump(libaoId, "LibaoLocalizationController:getTxtClr+++")
	if not libaoId or libaoId == "" then 
		return nil 
	end
	-- dump(self.bgSetingTbl[libaoId],"data+++")
	if self.bgSetingTbl[libaoId] then 
		local cellTxtClr = self.bgSetingTbl[libaoId][5]
		if cellTxtClr and cellTxtClr ~= "" then 
			local tbl = string.split(cellTxtClr, ",")
			if #tbl >= 3 then 
				return tbl[1],tbl[2],tbl[3]
			end
		end
	end
	if self.cellTxtClr and self.cellTxtClr ~= "" then
		local tbl = string.split(self.cellTxtClr, ",")
		if #tbl >= 3 then 
			return tbl[1],tbl[2],tbl[3]
		end
	end
	return nil
end

function LibaoLocalizationController:getNumClr(libaoId)
	if not libaoId or libaoId == "" then 
		return nil 
	end
	if self.bgSetingTbl[libaoId] then 
		local numClr = self.bgSetingTbl[libaoId][6]
		if numClr and numClr ~= "" then 
			local tbl = string.split(numClr, ",")
			if #tbl >= 3 then 
				return tbl[1],tbl[2],tbl[3]
			end
		end
	end
	if self.numClr and self.numClr  ~= "" then
		local tbl = string.split(self.numClr, ",")
		if #tbl >= 3 then 
			return tbl[1],tbl[2],tbl[3]
		end
	end
	return nil
end


return LibaoLocalizationController


