package com.madurai.dishreview.service;

import com.madurai.dishreview.entity.AppUser;
import com.madurai.dishreview.repository.AppUserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class AppUserService {

    @Autowired
    private AppUserRepository userRepository;

    public List<AppUser> getAllUsers() {
        return userRepository.findAll();
    }

    public Optional<AppUser> getUserById(Integer id) {
        return userRepository.findById(id);
    }

    public AppUser createUser(AppUser user) {
        return userRepository.save(user);
    }
}
