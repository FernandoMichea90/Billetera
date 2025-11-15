package com.billetera.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class HomeController {

    @GetMapping("/")
    public String home(Model model) {
        model.addAttribute("titulo", "Billetera");
        model.addAttribute("mensaje", "Bienvenido a tu aplicación de billetera");
        return "index";
    }
}

